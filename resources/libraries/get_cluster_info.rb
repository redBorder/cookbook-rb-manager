module RbManager
  module Helpers
    # { name => info } of the managers of the cluster, in member id (join) order.
    # The managers are the members of the cluster (cluster_members.rb), not the result of a chef
    # search. The data of each one comes from its node object (Chef::Node.load, read from postgres
    # by the chef server, not from the search index); if it cannot be loaded, from the last known
    # good list, and the topology is marked as degraded
    def get_cluster_info
      cluster_info = {}
      infos = {}

      cluster_members['members'].each do |member|
        name = member['name']
        mnode = cluster_member_node(name)
        if mnode
          info = cluster_info_entry(mnode)
          infos[name] = info
        else
          # Nothing known about it but its membership: it is kept, without services
          info = member_lkg_info(name) || { 'name' => name, 'ip' => nil, 'ipaddress_sync' => member['ipaddress_sync'], 'rb_time' => nil,
                                            'services' => [], 'cpu_cores' => nil, 'active_services' => nil }
          mark_topology_degraded("the node of #{name} could not be loaded")
        end
        cluster_info[name] = info.merge('member_id' => member['member_id'])
      end

      save_members_lkg_info(infos)
      cluster_info
    end

    # Node object of a member: this node, or Chef::Node.load (nil if it cannot be loaded). Cached
    # for the whole run
    def cluster_member_node(name)
      return node if name == node.name

      cache = node.run_state['cluster_member_nodes'] ||= {}
      return cache[name] if cache.key?(name)

      cache[name] = load_manager_node(name)
    end

    def load_manager_node(name)
      Chef::Node.load(name)
    rescue StandardError => e
      Chef::Log.warn("cluster members: the node of #{name} could not be loaded: #{e.message}")
      nil
    end

    def cluster_info_entry(mnode)
      mnode.normal['rb_time'] = Time.now.to_i if mnode.name == node.name && mnode['rb_time'].nil?
      services = mnode['redborder'] && mnode['redborder']['services'] ? mnode['redborder']['services'].to_h.select { |_s, on| on }.keys : []
      {
        'name' => mnode.name,
        'ip' => mnode['ipaddress'],
        'ipaddress_sync' => mnode['ipaddress_sync'],
        'rb_time' => mnode['rb_time'],
        'services' => services,
        'cpu_cores' => mnode['cpu'] ? mnode['cpu']['total'] : nil,
        # Services running on the manager at the end of its last chef run (nil until the
        # manager reports them, see configure_hosts)
        'active_services' => mnode['redborder'] ? mnode['redborder']['active_services'] : nil,
      }
    end

    def mark_topology_degraded(reason)
      members = cluster_members
      members['reasons'] << reason
      members['degraded'] = true
      Chef::Log.warn("Cluster topology degraded, the topology of zookeeper, seaweedfs and keepalived is kept: #{reason}")
    end
  end
end
