# Cookbook:: manager
# Recipe:: prepare_system
# Copyright:: 2024, redborder
# License:: Affero General Public License, Version 3

extend RbManager::Helpers
extend CincServer::Helpers

# Set services_group related with the node mode (core, full, ...)
node['redborder']['services_group'][node['redborder']['mode']].each { |s| node.default['redborder']['services'][s] = true }

# Only the chef-server primary runs erchef (#27577). chef-server comes in the services group of the
# mode, but in the other managers it is disabled: no erchef upstream, erchef.service name, memory nor
# cgroup for it there (managers_per_services, cluster_hosts, memory_services). A node whose role is
# unknown keeps it, nothing changes there (see chef_server_role)
if node['redborder']['services']['chef-server']
  node.run_state['chef_server_role'] = chef_server_role
  node.default['redborder']['services']['chef-server'] = false if node.run_state['chef_server_role'] == :secondary
end

node.run_state['cluster_installed'] = File.exist?('/etc/redborder/cluster-installed.txt')

# Set :ipaddress_sync: the address of this node in the sync network
# (serf.sync_net of rb_init_conf.yml), or the main address if it is unknown
ipaddress_sync = node['ipaddress']
begin
  init_conf = YAML.safe_load(File.read('/etc/redborder/rb_init_conf.yml'))
rescue StandardError => e
  Chef::Log.warn("Cannot read /etc/redborder/rb_init_conf.yml, using #{ipaddress_sync} as ipaddress_sync: #{e.message}")
end
init_conf = {} unless init_conf.is_a?(Hash)
sync_net = init_conf.dig('serf', 'sync_net').to_s.sub(%r{/.*}, '')

unless sync_net.empty?
  # "<net> [via <gw>] dev <iface> src <ip> uid 0": the address follows "src"
  route = `ip route get #{sync_net} 2>/dev/null`.lines.first.to_s.split
  src = route.index('src')
  ipaddress_sync = route[src + 1] if src && route[src + 1]
end

node.default[:ipaddress_sync] = ipaddress_sync

# get mac
mac_sync = `ip a | grep -w -B2 #{ipaddress_sync} | awk '{print toupper($2)}' | head -n 1 | tr -d '\n'`
node.default['mac_sync'] = mac_sync

# Configure and enable chef-client
dnf_package 'redborder-cinc-client' do
  action :upgrade
end

template '/etc/sysconfig/chef-client' do
  source 'sysconfig_chef-client.rb.erb'
  mode '0644'
  variables(interval: node['chef-client']['interval'],
            splay: node['chef-client']['splay'],
            options: node['chef-client']['options'])
end

# Chef keys: the admin key gives full control of the chef server, and with the data bag secret
# the passwords data bag can be read. Only root can read them, except the node key and the secret,
# which the webui also reads (chef_config.yml, settings)
# The group must exist now: on a new node the webui user is created later in this run
# and the webui (and its rake tasks) would start without access to the keys.
# Same as rb-scanner and the webui package: the webui user takes this group.
group 'webui' do
  system true
end
webui_group = 'webui'
directory '/etc/chef' do
  owner 'root'
  group 'root'
  mode '0755'
end
root_only_keys = %w(/etc/chef/admin.pem /etc/chef/redborder-validator.pem
                    /etc/cinc-project/admin.pem /etc/cinc-project/redborder-validator.pem)
webui_keys = %w(/etc/chef/client.pem /etc/chef/encrypted_data_bag_secret)
(root_only_keys + webui_keys).each do |key|
  file key do
    owner 'root'
    group webui_keys.include?(key) ? webui_group : 'root'
    mode webui_keys.include?(key) ? '0640' : '0600'
    only_if { ::File.exist?(key) }
  end
end

service 'chef-client' do
  if node['redborder']['services']['chef-client'] && node.run_state['cluster_installed']
    action [:enable, :start]
  else
    action [:stop]
  end
end

# get cluster domain
node.default['redborder']['cdomain'] = File.read('/etc/redborder/cdomain').chomp

# get managers information(name, ip, services...): the members of the cluster (cluster_members
# data bag, last known good list in /etc/redborder/cluster_members.json), in member id order
node.default['redborder']['cluster_info'] = get_cluster_info

# manager services
node.run_state['manager_services'] = manager_services
node.default['redborder']['manager']['services']['current'] = node.run_state['manager_services']

# get managers sorted by service
node.default['redborder']['managers_per_services'] = managers_per_service

node.run_state['organizations'] = get_orgs if node['redborder']['services']['http2k']

if node['redborder']['services']['redborder-vortex']
  node.run_state['pipelines'] = get_pipelines
  node.run_state['flow_sensors_info'] = get_all_flow_sensors_info['flow-sensor']
  node.run_state['ips_sensors_info'] = get_all_ips_sensors_info
  node.run_state['mobility_sensors_info'] = get_all_mobility_sensors_info
  node.run_state['monitors_sensors_info'] = get_all_monitors_sensors_info
end

# get elasticache nodes
begin
  elasticache = data_bag_item('rBglobal', 'elasticache')
rescue
  elasticache = {}
end

if !elasticache.empty? && !elasticache['cfg_address'].nil? && !elasticache['cfg_address'].empty? && !elasticache['cfg_port'].nil? && !elasticache['cfg_port'].empty?
  node.default['redborder']['memcached']['server_list'] = getElasticacheNodes(elasticache['cfg_address'], elasticache['cfg_port'])
  node.default['redborder']['memcached']['port'] = elasticache['cfg_port']
  node.default['redborder']['memcached']['hosts'] = joinHostArray2port(node['redborder']['memcached']['server_list'], node['redborder']['memcached']['port']).join(',')
  node.default['redborder']['memcached']['elasticache'] = true
else
  memcached_hosts = []
  node['redborder']['cluster_info'].select { |m| node['redborder']['managers_per_services']['memcached'].include? m }.map { |_, v| v['ipaddress_sync'] }.uniq.each do |ip|
    memcached_hosts << "#{ip}:#{node['redborder']['memcached']['port']}"
  end
  node.default['redborder']['memcached']['hosts'] = memcached_hosts
end

# get sensors info (skipping childs of proxy sensors)
node.run_state['sensors_info'] = get_sensors_info

node.run_state['sensors_info_childs_proxy'] = get_child_flow_sensors_info

# get sensors info full info of all sensors
node.run_state['sensors_info_all'] = get_sensors_all_info

# get sensors info excluding proxy sensors info
node.run_state['cluster_sensors_info'] = get_cluster_sensors_info

# get namespaces
node.run_state['namespaces'] = get_namespaces

node.run_state['managers'] = get_managers_all

# The topology could not be read completely this run (cluster_members.rb): zookeeper, seaweedfs
# and keepalived keep the one they have
node.run_state['topology_degraded'] = topology_degraded?
# A manager installed again keeps its member item: without zookeeper data it joins as a new member
forget_zookeeper_sync_without_data if node.run_state['manager_services'] && node.run_state['manager_services']['zookeeper'] && !topology_degraded?
node.default['redborder']['cluster_members']['ids'] = cluster_member_ids
node.default['redborder']['cluster_members']['degraded'] = topology_degraded?
node.default['redborder']['cluster_members']['reasons'] = cluster_members['reasons']

# keepalived
# Update keepalived status
node.run_state['has_balanced_service_enable'] = false
if node.run_state['manager_services']['keepalived']
  node.run_state['has_balanced_service_enable'] = true
else
  unless node['redborder']['manager']['balanced'].nil?
    node['redborder']['manager']['balanced'].each do |s|
      node.run_state['has_balanced_service_enable'] = true if node.run_state['manager_services'][s[:service]]
    end
  end
end
node.run_state['virtual_ips'], node.run_state['has_any_virtual_ip'] = get_virtual_ip_info(node.run_state['managers'])
node.run_state['virtual_ips_per_ip'] = get_virtual_ips_per_ip_info(node.run_state['virtual_ips'])
if File.exist?'/etc/lock/keepalived'
  node.run_state['manager_services']['keepalived'] = false
elsif node['redborder'].nil? || node['redborder']['dmidecode'].nil? || node['redborder']['dmidecode']['manufacturer'].nil? || node['redborder']['dmidecode']['manufacturer'].to_s.downcase == 'xen'
  if manager_index > 0 && !node.run_state['cluster_installed']
    node.run_state['manager_services']['keepalived'] = false
  else
    node.run_state['manager_services']['keepalived'] = node.run_state['has_any_virtual_ip'] and !File.exist?'/etc/lock/keepalived'
  end
else
  node.run_state['manager_services']['keepalived'] = node.run_state['has_any_virtual_ip'] and !File.exist?'/etc/lock/keepalived'
end

node.run_state['keepalived_unicast_config'] = if node.run_state['manager_services']['keepalived']
                                                get_keepalived_unicast_config(
                                                  node.run_state['virtual_ips_per_ip'],
                                                  node['redborder']['cluster_info'],
                                                  node['redborder']['managers_per_services'],
                                                  node['ipaddress'],
                                                  node['ipaddress_sync']
                                                )
                                              else
                                                {}
                                              end

# get string with all zookeeper hosts and port separated by commas, its needed for multiples services
node.default['redborder']['zookeeper']['zk_hosts'] = "zookeeper.service.#{node['redborder']['cdomain']}:#{node['redborder']['zookeeper']['port']}"

# set webui hosts
webui_hosts = node['redborder']['managers_per_services']['webui'].map { |z| "#{z}.#{node['redborder']['cdomain']}" if node['redborder']['cdomain'] }
node.default['redborder']['webui']['hosts'] = webui_hosts
node.run_state['auth_token'] = get_api_auth_token if File.exist?('/etc/redborder/cluster-installed.txt')

# erchef upstream of nginx: only the managers that run erchef (the chef-server primary, #27577),
# the same ones as the erchef name of /etc/hosts (cluster_hosts.rb). If none reports it running,
# every chef-server manager, as before
chef_servers = node['redborder']['managers_per_services']['chef-server'].to_a
erchef_managers = chef_servers.select { |m| service_running?('chef-server', m, node['redborder']['cluster_info'][m]) }
if erchef_managers.empty? && !chef_servers.empty?
  Chef::Log.warn("No chef-server manager reports erchef running: nginx uses all of them (#{chef_servers.join(', ')})")
  erchef_managers = chef_servers
end
erchef_hosts = erchef_managers.map { |z| "#{z}.#{node['redborder']['cdomain']}" if node['redborder']['cdomain'] }
node.default['redborder']['erchef']['hosts'] = erchef_hosts

http2k_hosts = node['redborder']['managers_per_services']['http2k'].map { |z| "#{z}.#{node['redborder']['cdomain']}" if node['redborder']['cdomain'] }
node.default['redborder']['http2k']['hosts'] = http2k_hosts

hub_hosts = node['redborder']['managers_per_services']['redborder-hub'].map { |z| "#{z}.#{node['redborder']['cdomain']}" if node['redborder']['cdomain'] }
node.default['redborder']['redborder-hub']['hosts'] = hub_hosts

grr_adminui_hosts = node['redborder']['managers_per_services']['grr-adminui'].map { |z| "#{z}.#{node['redborder']['cdomain']}" if node['redborder']['cdomain'] }
node.default['redborder']['grr-adminui']['hosts'] = grr_adminui_hosts

grr_fleetspeak_hosts = node['redborder']['managers_per_services']['grr-fleetspeak'].map { |z| "#{z}.#{node['redborder']['cdomain']}" if node['redborder']['cdomain'] }
node.default['redborder']['grr-fleetspeak']['hosts'] = grr_fleetspeak_hosts

rb_aioutliers_hosts = node['redborder']['managers_per_services']['rb-aioutliers'].map { |z| "#{z}.#{node['redborder']['cdomain']}" if node['redborder']['cdomain'] }
node.default['redborder']['rb-aioutliers']['hosts'] = rb_aioutliers_hosts

# rb-reputation listens in the sync network, where <manager>.<cdomain> resolves
rb_reputation_hosts = node['redborder']['managers_per_services']['rb-reputation'].map { |z| "#{z}.#{node['redborder']['cdomain']}" if node['redborder']['cdomain'] }
node.default['redborder']['rb-reputation']['hosts'] = rb_reputation_hosts.compact

aerospike_ips = node['redborder']['cluster_info'].select { |m| node['redborder']['managers_per_services']['aerospike'].include? m }.map { |_, v| v['ipaddress_sync'] }
node.default['redborder']['aerospike']['ips'] = aerospike_ips

# set kafka host index if kafka is enabled in this host
if node['redborder']['managers_per_services']['kafka'].include?(node.name)
  node.default['redborder']['kafka']['host_index'] = node['redborder']['managers_per_services']['kafka'].index(node.name)
end

# Set all nodes with s3 configured (nginx load balancer)
s3_hosts = node['redborder']['managers_per_services']['s3'].map { |z| "#{z}.#{node['redborder']['cdomain']}:#{node['seaweedfs']['s3_port']}" if node['redborder']['cdomain'] }
node.default['redborder']['s3']['s3_hosts'] = s3_hosts

# get an array of managers
managers_list = []
node['redborder']['cluster_info'].each_key { |mgr| managers_list << mgr }
node.default['redborder']['managers_list'] = managers_list

# hard disk
node.default['redborder']['manager']['hd_services_current'] = harddisk_services()

# memory
# getting total system memory less 10% reserved by system
sysmem_total = (node['memory']['total'].to_i * 0.90).to_i
# node attributes related with memory are changed inside the function to have simplicity using recursivity
memory_services(sysmem_total)

# License
modules = %w(ips flow monitor location api malware vault)

fmodules = []

modules.each do |x|
  if node['redborder'] && node['redborder']['manager'] && node['redborder']['manager']['modules'] && node['redborder']['manager']['modules'][x]
    fmodules << x if node['redborder']['manager']['modules'][x]
  else
    fmodules << x
  end
end

node.normal['redborder']['license']['fmodules'] = fmodules

# For each node add <node ip> <hostname>.<domain> to /etc/hosts
hosts_entries = node.run_state['managers'].map do |m|
  if m['ipaddress_sync'] && m['name'] && node['redborder']['cdomain']
    "#{m['ipaddress_sync']} #{m['name']}.#{node['redborder']['cdomain']}"
  end
end

hosts_entries.compact.each do |line|
  ip, fqdn = line.split
  # A manager reinstalled with another sync address: its previous line goes away, or that one
  # would still be the one resolved (the first one). Only "<ip> <fqdn>" lines, as these ones
  execute "Add #{line} to /etc/hosts" do
    command "sed -i -E '/^[0-9.]+[[:space:]]+#{Regexp.escape(fqdn)}[[:space:]]*$/d' /etc/hosts && echo '#{line}' >> /etc/hosts"
    not_if "grep -qE '^#{Regexp.escape(ip)}[[:space:]]+#{Regexp.escape(fqdn)}[[:space:]]*$' /etc/hosts"
  end
end

begin
  postgresql_vip = data_bag_item('rBglobal', 'ipvirtual-internal-postgresql')
rescue
  postgresql_vip = {}
end
# set internal virtual ip's in /etc/hosts
result = set_internal_vip(postgresql_vip['ip'], 'master.postgresql.service')
if result
  execute 'restart_webui' do
    command 'systemctl restart webui'
    only_if 'systemctl list-units --type=service --all | grep -q webui.service'
    only_if 'systemctl is-enabled webui'
    only_if 'systemctl is-active webui'
  end
end

# Build service list for rbcli
services = node['redborder']['services'] || []
systemd_services = node['redborder']['systemdservices'] || []
service_enablement = {}

systemd_services.each do |service_name, systemd_name|
  service_enablement[systemd_name.first] = services[service_name]
end

# Calculate druid indexer tasks
node.default['redborder']['druid-indexer-tasks'] = get_indexer_tasks

Chef::Log.info('Saving services enablement into /etc/redborder/services.json')
File.write('/etc/redborder/services.json', JSON.pretty_generate(service_enablement))
