require 'json'
require 'fileutils'
require 'timeout'

module RbManager
  # Cluster membership (#27592)
  #
  # Which managers form the cluster, and their stable member id, come from the 'cluster_members'
  # data bag, which the chef server keeps in postgres, and no longer from a chef search, which
  # reads the OpenSearch index and can return incomplete results without failing. One item per
  # manager:
  #   member_<id> => { member_id, name, ipaddress_sync, joined_at, state: active|retired }
  #
  # - Each manager creates its own item on its first chef-client run. Chef::DataBagItem#create only
  #   creates: the chef server refuses an existing item (409), so two managers never get the same
  #   id. Ids are never reused.
  # - A manager leaves the cluster only when an operator retires it (state retired). A missing
  #   item, a data bag that cannot be read or a manager whose node cannot be loaded is never a
  #   removal.
  # - Every manager keeps the last known good membership in /etc/redborder/cluster_members.json.
  #   It only grows (retired members are the only ones removed). A member that the data bag does
  #   not return is taken from it, and the data of a member whose node cannot be loaded too.
  #   In both cases node.run_state['topology_degraded'] is set: the consumers that depend on the
  #   topology (zookeeper, seaweedfs, keepalived) must not change it in that run.
  # - Migration: the first manager that finds the data bag empty seeds it, keeping the zookeeper
  #   ids of the running ensemble (server.N of zoo.cfg, or the old position in the list), and then
  #   the rest of the managers it knows of, in join order.
  module ClusterMembers
    BAG = 'cluster_members'.freeze
    PREFIX = 'member_'.freeze
    LKG_FILE = '/etc/redborder/cluster_members.json'.freeze
    ZOO_CFG = '/etc/zookeeper/zoo.cfg'.freeze
    MAX_ATTEMPTS = 50
  end

  module Helpers
    # Membership of the cluster, computed once per chef-client run:
    #   { 'members' => [member, ...] (active, by member_id), 'degraded' => bool, 'reasons' => [...] }
    def cluster_members
      node.run_state['cluster_members'] ||= compute_cluster_members
    end

    # { name => member_id } of the active members
    def cluster_member_ids
      cluster_members['members'].map { |m| [m['name'], m['member_id']] }.to_h
    end

    def topology_degraded?
      cluster_members['degraded']
    end

    # Sync addresses of the retired members (every retired item, also of a name that joined again),
    # without the ones an active member uses now. Consumers that only shrink on retires
    # (seaweedfs) use them
    def retired_member_ips
      active_ips = cluster_members['members'].map { |m| m['ipaddress_sync'] }
      (cluster_members['retired'] || []).map { |m| m['ipaddress_sync'] }.compact.uniq - active_ips
    end

    private

    def compute_cluster_members
      reasons = []
      lkg = read_members_lkg
      bag = read_members_bag

      if bag.nil?
        reasons << "the #{ClusterMembers::BAG} data bag could not be read"
      else
        if bag.empty?
          seed_members_bag(lkg)
          bag = read_members_bag
          reasons << "the #{ClusterMembers::BAG} data bag could not be read after seeding it" if bag.nil?
        end
        reasons << "#{node.name} could not be registered in the #{ClusterMembers::BAG} data bag" if bag && !register_member(bag, lkg)
      end

      members = merge_members(bag, lkg, reasons)
      write_members_lkg(members, lkg)

      unless reasons.empty?
        Chef::Log.warn("Cluster topology degraded, the topology of zookeeper, seaweedfs and keepalived is kept: #{reasons.join('; ')}")
      end
      { 'members' => members.values.sort_by { |m| m['member_id'] || Float::INFINITY }, 'degraded' => !reasons.empty?, 'reasons' => reasons,
        'retired' => @retired_members || [] }
    end

    # { name => member } of the data bag ({} if it does not exist), nil if it cannot be read. When a
    # name has several items (it was retired and joined again) the active one, or the newest, wins
    def read_members_bag
      # Chef::DataBag/DataBagItem.load instead of data_bag/data_bag_item: those log an ERROR when
      # the data bag does not exist yet (first run after the upgrade)
      items = Chef::DataBag.load(ClusterMembers::BAG).keys.select { |id| id.start_with?(ClusterMembers::PREFIX) }
      members = items.map { |id| normalize_member(Chef::DataBagItem.load(ClusterMembers::BAG, id).raw_data) }.compact
      @retired_members = members.select { |m| m['state'] == 'retired' }
      members.sort_by { |m| [m['state'] == 'active' ? 1 : 0, m['member_id']] }.map { |m| [m['name'], m] }.to_h
    rescue Net::HTTPClientException => e
      return {} if e.response.code == '404'
      Chef::Log.error("cluster members: reading the #{ClusterMembers::BAG} data bag: #{e.message}")
      nil
    rescue StandardError => e
      Chef::Log.error("cluster members: reading the #{ClusterMembers::BAG} data bag: #{e.message}")
      nil
    end

    def normalize_member(data)
      id = data['member_id'].to_i
      return if id <= 0 || data['name'].to_s.empty?
      data.reject { |k, _| %w(id chef_type data_bag).include?(k) }.merge('member_id' => id, 'state' => data['state'] || 'active')
    end

    # The item member_<id>, normalized; nil if it cannot be loaded
    def load_member_item(id)
      normalize_member(Chef::DataBagItem.load(ClusterMembers::BAG, "#{ClusterMembers::PREFIX}#{id}").raw_data)
    rescue StandardError
      nil
    end

    # Creates the item of this manager if it has none, and keeps its sync address up to date. Each
    # manager only writes its own item. Returns false if it could not be done
    def register_member(bag, lkg)
      ip = node['ipaddress_sync'].to_s
      mine = bag[node.name]
      if mine && mine['state'] == 'active'
        return true if ip.empty? || mine['ipaddress_sync'] == ip

        updated = mine.merge('ipaddress_sync' => ip)
        return false unless save_member(updated)
        bag[node.name] = updated
        return true
      end

      # A known id: the one this manager had in the last known good list, or its zookeeper id,
      # if no other member has it. Else the next one after every id in use or in use before
      taken = bag.values.map { |m| m['member_id'] }
      preferred = [lkg.dig(node.name, 'member_id'), zookeeper_server_ids[node.name]].compact.find { |id| !taken.include?(id) }
      candidate = preferred || next_member_id(bag, lkg)

      ClusterMembers::MAX_ATTEMPTS.times do
        # zookeeper_synced_at nil: a new member, its zookeeper has no data yet (zookeeper_ensemble_ids)
        member = { 'member_id' => candidate, 'name' => node.name, 'ipaddress_sync' => ip, 'joined_at' => Time.now.to_i, 'state' => 'active',
                   'zookeeper_synced_at' => nil }
        case create_member(member)
        when :created
          Chef::Log.info("cluster members: #{node.name} joined the cluster as member #{candidate}")
          bag[node.name] = member
          return true
        when :conflict
          owner = load_member_item(candidate)
          if owner && owner['name'] == node.name && owner['state'] == 'active'
            bag[node.name] = owner
            return true
          end
          taken << candidate
          candidate = [next_member_id(bag, lkg), (taken.max || 0) + 1].max
        else
          return false
        end
      end
      false
    end

    def next_member_id(bag, lkg)
      ids = bag.values.map { |m| m['member_id'] } + lkg.values.map { |m| m['member_id'] } + zookeeper_server_ids.values
      ids.compact.max.to_i + 1
    end

    # The first manager that finds the data bag empty (an existing cluster that is being upgraded)
    # creates the items of every manager it knows of. Ids, in this order:
    #   - the last known good list of this manager (the data bag was lost)
    #   - zookeeper: server.N of zoo.cfg, else the old position in the list of zookeeper managers
    #     (index + 1, as cookbook-zookeeper computed it), so the ensemble keeps its ids
    #   - the other managers, in join order (rb_time), after the highest id
    # Two managers seeding at the same time compute the same items: create refuses the repeated ones
    def seed_members_bag(lkg)
      create_members_bag
      seeds = {}
      lkg.each_value { |m| seeds[m['name']] = m['member_id'] if m['member_id'] }
      legacy = legacy_cluster_managers
      zk = zookeeper_server_ids
      if zk.empty?
        zk = legacy.select { |_name, info| info['services'].to_a.include?('zookeeper') }.keys.each_with_index.map { |name, i| [name, i + 1] }.to_h
      end
      zk.each { |name, id| seeds[name] ||= id unless seeds.values.include?(id) }
      legacy.each_key { |name| seeds[name] ||= seeds.values.max.to_i + 1 }

      seeds.each do |name, id|
        ip = name == node.name ? node['ipaddress_sync'] : legacy.dig(name, 'ipaddress_sync') || lkg.dig(name, 'ipaddress_sync')
        member = { 'member_id' => id, 'name' => name, 'ipaddress_sync' => ip.to_s, 'joined_at' => legacy.dig(name, 'rb_time') || Time.now.to_i, 'state' => 'active' }
        Chef::Log.info("cluster members: seeding #{name} as member #{id}") if create_member(member) == :created
      end
    end

    def create_members_bag
      Chef::ServerAPI.new(Chef::Config[:chef_server_url]).post('data', 'name' => ClusterMembers::BAG)
    rescue Net::HTTPClientException => e
      raise unless e.response.code == '409'
    end

    def create_member(member)
      item = Chef::DataBagItem.new
      item.data_bag(ClusterMembers::BAG)
      item.raw_data = member.merge('id' => "#{ClusterMembers::PREFIX}#{member['member_id']}")
      item.create
      :created
    rescue Net::HTTPClientException => e
      return :conflict if e.response.code == '409'
      Chef::Log.error("cluster members: creating #{ClusterMembers::BAG}/#{ClusterMembers::PREFIX}#{member['member_id']}: #{e.message}")
      :error
    rescue StandardError => e
      Chef::Log.error("cluster members: creating #{ClusterMembers::BAG}/#{ClusterMembers::PREFIX}#{member['member_id']}: #{e.message}")
      :error
    end

    def save_member(member)
      item = Chef::DataBagItem.new
      item.data_bag(ClusterMembers::BAG)
      item.raw_data = member.merge('id' => "#{ClusterMembers::PREFIX}#{member['member_id']}")
      item.save
      true
    rescue StandardError => e
      Chef::Log.error("cluster members: saving #{ClusterMembers::BAG}/#{ClusterMembers::PREFIX}#{member['member_id']}: #{e.message}")
      false
    end

    # The managers that the chef search returns, in join order, as the old cluster_info. Only used
    # to seed the data bag and as a cross-check
    def legacy_cluster_managers
      search(:node, 'role:manager').sort_by { |n| n['rb_time'] || Float::INFINITY }.map do |n|
        services = n['redborder'] && n['redborder']['services'] ? n['redborder']['services'].to_h.select { |_s, on| on }.keys : []
        [n.name, { 'ipaddress_sync' => n['ipaddress_sync'], 'rb_time' => n['rb_time'], 'services' => services }]
      end.to_h
    rescue StandardError => e
      Chef::Log.warn("cluster members: chef search of the managers failed: #{e.message}")
      {}
    end

    # { name => N } of the server.N lines of the local zoo.cfg
    def zookeeper_server_ids
      @zookeeper_server_ids ||= read_zookeeper_server_ids
    end

    def read_zookeeper_server_ids
      File.readlines(ClusterMembers::ZOO_CFG).each_with_object({}) do |line, ids|
        m = line.match(/^\s*server\.(\d+)\s*=\s*([^.:\s]+)/)
        ids[m[2]] = m[1].to_i if m
      end
    rescue StandardError
      {}
    end

    # Active members: the data bag, plus every member of the last known good list that the data
    # bag does not return (unless it retired it). Without data bag, the last known good list.
    # This manager is always a member
    def merge_members(bag, lkg, reasons)
      members = {}
      (bag || {}).each { |name, m| members[name] = m if m['state'] == 'active' }
      lkg.each do |name, m|
        next if members.key?(name)
        next if bag && bag[name] && bag[name]['state'] == 'retired'
        reasons << "#{name} is missing in the #{ClusterMembers::BAG} data bag" if bag
        members[name] = m
      end
      unless members.key?(node.name)
        reasons << "#{node.name} has no member id yet"
        members[node.name] = { 'member_id' => nil, 'name' => node.name, 'ipaddress_sync' => node['ipaddress_sync'].to_s, 'state' => 'active' }
      end
      members
    end

    public

    # Keeps in the last known good list the cluster_info entry ('info') of the members whose node
    # could be loaded, to use it in a run that cannot load them
    def save_members_lkg_info(infos)
      lkg = read_members_lkg
      data = lkg.map { |name, m| [name, infos[name] ? m.merge('info' => infos[name]) : m] }.to_h
      write_members_file(data) unless data == lkg
    end

    # The 'info' (cluster_info entry) of a member in the last known good list
    def member_lkg_info(name)
      read_members_lkg.dig(name, 'info')
    end

    # Ensemble of zookeeper: { name => member_id } of the zookeeper managers that go in zoo.cfg.
    #
    # Two or more new managers (their zookeeper has no data) must never be a majority of the
    # ensemble: they could elect a leader among themselves with an empty state, and the managers
    # with the data would join it and lose everything (seen when two managers were installed at
    # the same time on a one-manager cluster). With at most one new member the rest are a
    # majority, and a member with data always wins the election (highest zxid). So the ensemble
    # is every member with data plus the new member with the lowest id; the other new members
    # wait (their zookeeper is stopped) and join one by one in later runs.
    #
    # A member has data when its item has zookeeper_synced_at (mark_zookeeper_synced), or when
    # its item has no zookeeper_synced_at at all: an item of an older cookbook or seeded from an
    # existing cluster, so a member of the running ensemble. New members are created with nil.
    def zookeeper_ensemble_ids(zookeeper_managers)
      members = cluster_members['members'].select { |m| m['member_id'] && zookeeper_managers.include?(m['name']) }
      synced, pending = members.partition { |m| !m.key?('zookeeper_synced_at') || m['zookeeper_synced_at'] }
      pending = pending.sort_by { |m| m['member_id'] }
      waiting = pending.drop(1)
      unless waiting.empty?
        Chef::Log.info("zookeeper: #{pending.first['name']} is joining the ensemble, #{waiting.map { |m| m['name'] }.join(', ')} " \
                       'will join when it has the data')
      end
      (synced + pending.first(1)).sort_by { |m| m['member_id'] }.map { |m| [m['name'], m['member_id']] }.to_h
    end

    # Marks in the item of this manager that its zookeeper has the data of the ensemble: it serves
    # as leader or follower with its member id, or as standalone when zoo.cfg has only this
    # manager (the only member: its data is the data of the ensemble). A standalone zookeeper with
    # any other zoo.cfg does not count: the zookeeper of a new node can run standalone, with the
    # config of the package and no data, while its zoo.cfg already lists the ensemble
    def mark_zookeeper_synced
      mine = own_member_item
      return if mine.nil? || mine['zookeeper_synced_at']

      mode = zookeeper_four_letter('stat')[/^Mode: (\w+)/, 1]
      synced = if %w(leader follower).include?(mode)
                 zookeeper_four_letter('conf')[/^serverId=(\d+)/, 1].to_i == mine['member_id']
               else
                 mode == 'standalone' && read_zookeeper_server_ids == { node.name => mine['member_id'] }
               end
      return unless synced

      Chef::Log.info("zookeeper: #{node.name} has the data of the ensemble (#{mode})") if save_member(mine.merge('zookeeper_synced_at' => Time.now.to_i))
    end

    # A manager installed again with the same name keeps its item, but its zookeeper has no data:
    # it is a new member again until mark_zookeeper_synced
    def forget_zookeeper_sync_without_data
      mine = own_member_item
      return if mine.nil? || !mine['zookeeper_synced_at'] || zookeeper_has_data?

      Chef::Log.warn("zookeeper: #{node.name} has no zookeeper data, it joins the ensemble as a new member")
      return unless save_member(mine.merge('zookeeper_synced_at' => nil))

      member = cluster_members['members'].find { |m| m['name'] == node.name }
      member['zookeeper_synced_at'] = nil if member
    end

    private

    def own_member_item
      id = cluster_member_ids[node.name]
      id && load_member_item(id)
    end

    # Answer of a zookeeper four letter word command ('' if zookeeper does not answer)
    def zookeeper_four_letter(command)
      require 'socket'
      Timeout.timeout(5) do
        TCPSocket.open('127.0.0.1', node['zookeeper'] && node['zookeeper']['port'] || 2181) do |s|
          s.write(command)
          s.read.to_s
        end
      end
    rescue StandardError
      ''
    end

    # The data dir of zoo.cfg has transactions or a snapshot after the empty one (snapshot.0)
    def zookeeper_has_data?
      datadir = File.read(ClusterMembers::ZOO_CFG)[/^\s*dataDir\s*=\s*(\S+)/, 1]
      return false if datadir.nil?

      Dir.glob("#{datadir}/version-2/{log,snapshot}.*").any? { |f| File.basename(f) != 'snapshot.0' }
    rescue StandardError
      false
    end

    def read_members_lkg
      data = JSON.parse(File.read(ClusterMembers::LKG_FILE))
      data['members'].is_a?(Hash) ? data['members'] : {}
    rescue Errno::ENOENT
      {}
    rescue StandardError => e
      Chef::Log.warn("cluster members: #{ClusterMembers::LKG_FILE} could not be read: #{e.message}")
      {}
    end

    # The last known good list only grows: members keeps every member of it that was not retired.
    # Members without an id are not written
    def write_members_lkg(members, lkg)
      data = members.select { |_name, m| m['member_id'] }
      data = data.map { |name, m| [name, (lkg[name] || {}).merge(m)] }.to_h
      write_members_file(data) unless data == lkg
    end

    def write_members_file(data)
      FileUtils.mkdir_p(File.dirname(ClusterMembers::LKG_FILE))
      tmp = "#{ClusterMembers::LKG_FILE}.tmp"
      File.open(tmp, 'w', 0o600) { |f| f.write(JSON.pretty_generate('members' => data.sort_by { |_n, m| m['member_id'] }.to_h)) }
      File.rename(tmp, ClusterMembers::LKG_FILE)
    rescue StandardError => e
      Chef::Log.error("cluster members: #{ClusterMembers::LKG_FILE} could not be written: #{e.message}")
    end
  end
end
