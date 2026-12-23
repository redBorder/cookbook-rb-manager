require 'ipaddr'
require 'json'
require 'yaml'

module RbManager
  module Helpers
    # Names resolved through /etc/hosts as <name>.service[.<cdomain>] (see
    # rb_update_hosts.sh). Each name points to the managers that run the service:
    #   name => [service in managers_per_services, network of the address]
    # 'sync' is the sync network address (ipaddress_sync), 'mgt' the main one (ipaddress)
    CLUSTER_SERVICE_NAMES = {
      'aerospike' => %w(aerospike sync),
      'airflow-dag-processor' => %w(airflow-dag-processor sync),
      'airflow-scheduler' => %w(airflow-scheduler sync),
      'airflow-triggerer' => %w(airflow-triggerer sync),
      'airflow-webserver' => %w(airflow-webserver mgt),
      'cape' => %w(cape sync),
      'cape-processor' => %w(cape-processor sync),
      'cape-rooter' => %w(cape-rooter sync),
      'cape-web' => %w(cape-web sync),
      'drill' => %w(drill sync),
      'druid-broker' => %w(druid-broker sync),
      'druid-coordinator' => %w(druid-coordinator sync),
      'druid-historical' => %w(druid-historical sync),
      'druid-indexer' => %w(druid-indexer sync),
      'druid-middlemanager' => %w(druid-middlemanager sync),
      'druid-overlord' => %w(druid-overlord sync),
      'druid-router' => %w(druid-router sync),
      'erchef' => %w(chef-server sync),
      'freeradius' => %w(radiusd mgt),
      'grr-adminui' => %w(grr-adminui mgt),
      'grr-fleetspeak' => %w(grr-fleetspeak mgt),
      'grr-frontend' => %w(grr-frontend mgt),
      'http2k' => %w(http2k mgt),
      'kafka' => %w(kafka sync),
      'memcached' => %w(memcached sync),
      'n2klocd' => %w(n2klocd mgt),
      'nginx' => %w(nginx mgt),
      'postgresql' => %w(postgresql sync),
      'rb-aioutliers' => %w(rb-aioutliers mgt),
      'rb-druid-indexer' => %w(rb-druid-indexer mgt),
      'rb-reputation' => %w(rb-reputation mgt),
      'redborder-agents' => %w(redborder-agents sync),
      'redborder-ale' => %w(redborder-ale mgt),
      'redborder-cep' => %w(redborder-cep sync),
      'redborder-hub' => %w(redborder-hub mgt),
      'redborder-mem2incident' => %w(redborder-mem2incident mgt),
      'redborder-netflow2kafka' => %w(redborder-netflow2kafka mgt),
      'redborder-nmsp' => %w(redborder-nmsp mgt),
      'redborder-sflow2kafka' => %w(redborder-sflow2kafka mgt),
      'redborder-vortex' => %w(redborder-vortex sync),
      'redis' => %w(redis sync),
      'rsyslog' => %w(rsyslog mgt),
      's3' => %w(s3 sync),
      'webui' => %w(webui mgt),
      'zookeeper' => %w(zookeeper sync),
    }.freeze

    # Services that can be external (rBglobal/external_services): their names
    # are only managed while they run in the cluster
    EXTERNAL_CAPABLE_SERVICES = %w(s3 postgresql).freeze

    # Map read by rb_update_hosts.sh (/etc/redborder/cluster_hosts.json):
    #   nodes:    [{ name, ip }] one per manager (sync address)
    #   services: { name => [{ node, ip }] } this node first, then the rest
    #             rotated, so that each manager uses a different first address
    # A manager is only listed for a service while the service runs there, like
    # the Consul health checks: a manager that joins the cluster has the services
    # assigned before it configures them (e.g. the webui uses s3.service before
    # seaweedfs is set up), and a service can be assigned and stopped. This node
    # is checked with systemctl, the others with the services they reported in
    # their last chef run (active_services). If none of the managers runs the
    # service, all of them are listed anyway.
    def cluster_hosts_map(external_services = nil)
      cluster_info = node['redborder']['cluster_info'].to_h
      managers_per_services = node['redborder']['managers_per_services'].to_h
      names = cluster_info.keys.sort
      shift = names.index(node.name) || 0

      nodes = names.map { |name| { 'name' => name, 'ip' => cluster_info[name]['ipaddress_sync'] } }
      nodes.reject! { |n| n['ip'].to_s.empty? }

      services = {}
      CLUSTER_SERVICE_NAMES.each do |dns_name, (service, network)|
        if EXTERNAL_CAPABLE_SERVICES.include?(service) && external_services.to_h[service] != 'onpremise'
          next
        end

        entries = Array(managers_per_services[service]).sort.map do |manager|
          info = cluster_info[manager]
          next if info.nil?

          ip = network == 'mgt' ? info['ip'] : info['ipaddress_sync']
          { 'node' => manager, 'ip' => ip } unless ip.to_s.empty?
        end.compact
        next if entries.empty?

        running = entries.select { |e| service_running?(service, e['node'], cluster_info[e['node']]) }
        entries = running unless running.empty?

        local = entries.select { |e| e['node'] == node.name }
        others = entries - local
        others = others.rotate(shift % others.size) unless others.empty?
        services[dns_name] = local + others
      end

      {
        'cdomain' => node['redborder']['cdomain'],
        'hostname' => node.name,
        'nodes' => nodes,
        'services' => services,
      }
    end

    # Services of CLUSTER_SERVICE_NAMES running on this node, saved in the node
    # (redborder/active_services) at the end of the chef run for the other managers
    def active_cluster_services
      CLUSTER_SERVICE_NAMES.values.map(&:first).uniq.sort.select { |service| local_service_active?(service) }
    end

    def service_running?(service, manager, info)
      return local_service_active?(service) if manager == node.name

      reported = info && info['active_services']
      # A manager that has not reported its services yet (older cookbook)
      return true unless reported.is_a?(Array)

      reported.include?(service)
    end

    def local_service_active?(service)
      # Same translation as rbcli (redborder/systemdservices): the first unit is
      # the main one (s3 => seaweedfs-filer, chef-server => opscode-erchef)
      unit = Array(node.dig('redborder', 'systemdservices', service)).first || service
      return false unless shell_out('systemctl', 'is-active', '--quiet', "#{unit}.service").exitstatus == 0

      # s3.service is served by nginx (443): with the filer running but no s3 vhost yet (a chef
      # run that failed before configuring it) the requests would reach the webui (500). Then
      # this node must not be listed: the next runs could not use S3 (cookbook files, webui)
      # and would never get to configure the vhost
      return ::File.exist?('/etc/nginx/conf.d/s3.conf') if service == 's3'

      true
    rescue StandardError
      true
    end

    # Upstream DNS servers for /etc/resolv.conf. Searched in this order:
    # the wizard (rb_init_conf.yml), the ones saved in a previous run, the
    # recursors of the old Consul DNS, and the resolv.conf files. Addresses of the
    # cluster itself (the old Consul DNS) are discarded.
    def upstream_dns_servers
      cluster_ips = node['redborder']['cluster_info'].to_h.values.flat_map { |i| [i['ip'], i['ipaddress_sync']] }
      cluster_ips += [node['ipaddress'], node['ipaddress_sync']]
      cluster_ips = cluster_ips.compact.map(&:to_s)

      candidates = [
        -> { wizard_dns_servers },
        -> { node.dig('redborder', 'dns_servers') },
        -> { node.dig('consul', 'dns_local_ip') },
        -> { resolv_conf_nameservers('/etc/redborder/original_resolv.conf') },
        -> { resolv_conf_nameservers('/etc/resolv.conf') },
      ]

      candidates.each do |candidate|
        servers = Array(candidate.call).flat_map { |s| s.to_s.split(/[\s,]+/) }.map(&:strip).uniq
        servers = servers.select { |s| valid_dns_server?(s) && !cluster_ips.include?(s) }
        return servers unless servers.empty?
      end
      []
    end

    # True when every manager of the cluster is alive in serf with the tag
    # cluster=ready, that is, all of them resolve the cluster names without Consul
    def all_managers_cluster_ready?
      managers = node['redborder']['cluster_info'].to_h.keys
      members = JSON.parse(shell_out('serf members -format json').stdout)['members']
      ready = members.select { |m| m['status'] == 'alive' && m.dig('tags', 'cluster') == 'ready' }.map { |m| m['name'] }
      !managers.empty? && (managers - ready).empty?
    rescue StandardError
      false
    end

    def wizard_dns_servers
      init_conf = YAML.safe_load(::File.read('/etc/redborder/rb_init_conf.yml'))
      init_conf.is_a?(Hash) ? init_conf.dig('network', 'dns') : nil
    rescue StandardError
      nil
    end

    def resolv_conf_nameservers(file)
      return [] unless ::File.exist?(file)

      ::File.readlines(file).map { |l| l[/^\s*nameserver\s+(\S+)/, 1] }.compact
    rescue StandardError
      []
    end

    def valid_dns_server?(address)
      ip = IPAddr.new(address)
      !ip.loopback?
    rescue IPAddr::InvalidAddressError
      false
    end
  end
end
