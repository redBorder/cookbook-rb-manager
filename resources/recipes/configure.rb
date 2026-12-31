# Cookbook:: manager
# Recipe:: configure
# Copyright:: 2024, redborder
# License:: Affero General Public License, Version 3

Chef::Recipe.include RbManager::Helpers

# Services configuration

# manager services
managers = node.run_state['managers']
manager_services = node.run_state['manager_services']
node.default['redborder']['manager']['services']['current'] = node.run_state['manager_services']
virtual_ips = node.run_state['virtual_ips']
virtual_ips_per_ip = node.run_state['virtual_ips_per_ip']
flow_sensor_in_proxy_nodes = find_sensor_in_proxy_nodes('flow')
vault_sensor_in_proxy_nodes = find_sensor_in_proxy_nodes('vault')
user_sensor_map_data = get_user_sensor_map
enables_celery_worker = enables_celery_worker?

# Save previous webui VIP for this run
previous_nginx_vip = node.normal.dig('redborder', 'previous_nginx_vip')
previous_nginx_vip = nil if previous_nginx_vip.is_a?(Hash) && previous_nginx_vip.empty?

# bash 'upload_cookbooks' do
#   code 'bash /usr/lib/redborder/bin/rb_upload_cookbooks.sh'
#   only_if { ::File.exist?('/root/.upload-cookbooks') }
#   notifies :delete, 'file[/root/.upload-cookbooks]', :immediately
# end

# file '/root/.upload-cookbooks' do
#   action :nothing
# end

rb_common_config 'Configure common' do
  action :configure
end

rb_selinux_config 'Configure Selinux' do
  if shell_out('getenforce').stdout.chomp == 'Disabled'
    action :remove
  else
    action :add
  end
end

# Sudoers
template '/etc/sudoers.d/redborder-manager' do
  source 'redborder-manager.erb'
  owner 'root'
  group 'root'
  mode '0440'
  retries 2
end

rb_firewall_config 'Configure Firewall' do
  flow_sensors node.run_state['sensors_info_all']['flow-sensor']
  flow_sensor_in_proxy_nodes flow_sensor_in_proxy_nodes
  vault_sensors node.run_state['sensors_info_all']['vault-sensor']
  vault_sensor_in_proxy_nodes vault_sensor_in_proxy_nodes
  sync_ip node['ipaddress_sync']
  ip_addr node['ipaddress']
  previous_nginx_vip previous_nginx_vip
  current_nginx_vip virtual_ips.dig('external', 'nginx', 'ip')
  manager_services manager_services

  has_virbr0 = system('ip link show virbr0 > /dev/null 2>&1')
  libvirt_services = %w(cape cape-processor cape-rooter)
  needs_libvirt = libvirt_services.any? { |svc| manager_services[svc] }
  libvirt_zone_action (needs_libvirt && has_virbr0) ? :create : :delete
  needs_libvirt_zone needs_libvirt

  action(
    if manager_services['firewall']
      [:manage_libvirt_zone, :add, :cleanup_virtual_ip_rules]
    else
      [:manage_libvirt_zone, :remove, :cleanup_virtual_ip_rules]
    end
  )
end

# Cluster name resolution (/etc/hosts, resolv.conf). It replaces Consul
include_recipe 'rb-manager::configure_hosts'

s3_secrets = {}

begin
  s3_secrets = data_bag_item('passwords', 's3').to_hash
rescue
  s3_secrets = {}
end

s3_malware_secrets = {}

begin
  s3_malware_secrets = data_bag_item('rBglobal', 'malware-bucket').to_hash
rescue
  s3_malware_secrets = {}
end

# Also in the chef-server secondaries (chef-server disabled in prepare_system): :add keeps their
# opscode-* services disabled and their runit leftovers unlinked
cinc_server_config 'Configure chef services' do
  if manager_services['chef-server'] || node.run_state['chef_server_role'] == :secondary
    memory node['redborder']['memory_services']['chef-server']['memory']
    postgresql false
    postgresql_memory node['redborder']['memory_services']['postgresql']['memory']
    chef_active manager_services['chef-server']
    ipaddress node['ipaddress_sync']
    s3_secrets s3_secrets
    action :add
  else
    action :remove
  end
end

# Determine external
begin
  external_services = data_bag_item('rBglobal', 'external_services')
rescue => e
  Chef::Log.warn("Failed to load external_services data bag: #{e.message}")
  external_services = nil
end

postgresql_config 'Configure postgresql' do
  if manager_services['postgresql'] && external_services&.dig('postgresql') == 'onpremise'
    cdomain node['redborder']['cdomain']
    ipaddress node['ipaddress_sync']
    action :add
  elsif !external_services.nil?
    action :remove
  else
    Chef::Log.warn('Skipped PostgreSQL removal/deregistration due to missing external_services data')
    action :nothing
  end
end

vrrp_secrets = {}

if manager_services['keepalived']
  vrrp_secrets = (optional_data_bag_item('passwords', 'vrrp') || {}).to_hash
end

# A degraded topology (cluster_members.rb) can have managers whose node could not be loaded: they
# come from the last known good list without their attributes (network, services). keepalived
# keeps the configuration it has (priorities, virtual servers) until the topology is complete
keep_keepalived = manager_services['keepalived'] && node.run_state['topology_degraded'] &&
                  File.exist?('/etc/keepalived/keepalived.conf')
Chef::Log.warn('keepalived: incomplete cluster topology, the current configuration is kept') if keep_keepalived

keepalived_config 'Configure keepalived' do
  if keep_keepalived
    action :nothing
  elsif manager_services['keepalived']
    vrrp_secrets vrrp_secrets
    virtual_ips virtual_ips
    virtual_ips_per_ip virtual_ips_per_ip
    managers managers
    balanced_services node['redborder']['manager']['balanced']
    has_any_virtual_ip node.run_state['has_any_virtual_ip']
    manager_services manager_services
    ipmgt node['ipaddress']
    iface_management node['redborder']['management_interface']
    ipaddress_sync node['ipaddress_sync']
    managers_per_service node['redborder']['managers_per_services']
    unicast_config node.run_state['keepalived_unicast_config']
    action :add
  else
    action :remove
  end
end

# server.<member id> and myid = member id: stable when managers join or leave. Only one manager
# without zookeeper data joins the ensemble at a time (zookeeper_ensemble_ids): the other new
# ones keep zookeeper stopped until it is their turn. With an incomplete topology the ensemble
# is kept as it is (cookbook-zookeeper)
zookeeper_managers = node['redborder']['managers_per_services']['zookeeper'].to_a
zookeeper_ids = zookeeper_ensemble_ids(zookeeper_managers)
zookeeper_waiting = manager_services['zookeeper'] && !node.run_state['topology_degraded'] && !zookeeper_ids.key?(node.name)
zookeeper_hosts = node.run_state['topology_degraded'] ? zookeeper_managers : zookeeper_ids.keys
Chef::Log.info("zookeeper: #{node.name} waits for its turn to join the ensemble, zookeeper stays stopped") if zookeeper_waiting

zookeeper_config 'Configure Zookeeper' do
  if manager_services['zookeeper'] && !zookeeper_waiting
    port node['zookeeper']['port']
    memory node['redborder']['memory_services']['zookeeper']['memory']
    hosts zookeeper_hosts
    server_ids node['redborder']['cluster_members']['ids'].to_hash.select { |name, _id| zookeeper_hosts.include?(name) }
    topology_degraded node.run_state['topology_degraded']
    ipaddress node['ipaddress_sync']
    action :add
  else
    action :remove
  end
end

# The other new managers wait until this one has the data of the ensemble
# (the block runs in the resource: the helper is called on the recipe)
recipe = self
ruby_block 'mark_zookeeper_synced' do
  block { recipe.mark_zookeeper_synced }
  ignore_failure true
  only_if { manager_services['zookeeper'] && !zookeeper_waiting && !node.run_state['topology_degraded'] }
end

kafka_config 'Configure Kafka' do
  if manager_services['kafka']
    memory node['redborder']['memory_services']['kafka']['memory']
    maxsize node['redborder']['manager']['hd_services_current']['kafka']
    managers_list node['redborder']['managers_per_services']['kafka']
    zk_hosts node['redborder']['zookeeper']['zk_hosts']
    host_index node['redborder']['kafka']['host_index']
    ipaddress node['ipaddress_sync']
    # Read once in prepare_system (all_roles): kafka does not load every role again
    namespaces node.run_state['namespaces'] if respond_to?(:namespaces)
    action :add
  else
    action :remove
  end
end

if manager_services['druid-coordinator'] || manager_services['druid-overlord'] || manager_services['druid-broker'] || manager_services['druid-middlemanager'] || manager_services['druid-historical'] || manager_services['druid-indexer']
  %w(druid-broker druid-coordinator druid-historical
  druid-middlemanager druid-overlord druid-router druid-indexer).each do |druid_service|
    service druid_service do
      supports status: true, start: true, restart: true, reload: true
      action :nothing
    end
  end

  druid_common 'Configure druid common resources' do
    name node['hostname']
    zookeeper_hosts node['redborder']['zookeeper']['zk_hosts']
    memcached_hosts node['redborder']['memcached']['hosts']
    s3_service s3_secrets['s3_host']
    s3_port node['seaweedfs']['s3_port']
    s3_secrets s3_secrets
    action :add
    notifies :restart, 'service[druid-broker]', :delayed if manager_services['druid-broker']
    notifies :restart, 'service[druid-coordinator]', :delayed if manager_services['druid-coordinator']
    notifies :restart, 'service[druid-historical]', :delayed if manager_services['druid-historical']
    notifies :restart, 'service[druid-middlemanager]', :delayed if manager_services['druid-middlemanager']
    notifies :restart, 'service[druid-overlord]', :delayed if manager_services['druid-overlord']
    notifies :restart, 'service[druid-indexer]', :delayed if manager_services['druid-indexer']
    notifies :restart, 'service[druid-router]', :delayed if manager_services['druid-router']
  end
else
  druid_common 'Delete druid common resources' do
    action :remove
  end
end

druid_coordinator 'Configure Druid Coordinator' do
  if manager_services['druid-coordinator']
    name node['hostname']
    cdomain node['redborder']['cdomain']
    ipaddress node['ipaddress_sync']
    memory_kb node['redborder']['memory_services']['druid-coordinator']['memory']
    action :add
  else
    action :remove
  end
end

druid_overlord 'Configure Druid Overlord' do
  if manager_services['druid-overlord']
    name node['hostname']
    cdomain node['redborder']['cdomain']
    ipaddress node['ipaddress_sync']
    memory_kb node['redborder']['memory_services']['druid-overlord']['memory']
    action :add
  else
    action :remove
  end
end

druid_broker 'Configure Druid Broker' do
  if manager_services['druid-broker']
    name node['hostname']
    cdomain node['redborder']['cdomain']
    ipaddress node['ipaddress_sync']
    memory_kb node['redborder']['memory_services']['druid-broker']['memory']
    cpu_num node['cpu']['total'].to_i
    action :add
  else
    action :remove
  end
end

druid_middlemanager 'Configure Druid MiddleManager' do
  if manager_services['druid-middlemanager']
    name node['hostname']
    cdomain node['redborder']['cdomain']
    ipaddress node['ipaddress_sync']
    memory_kb node['redborder']['memory_services']['druid-middlemanager']['memory']
    s3_secrets s3_secrets
    action :add
  else
    action :remove
  end
end

druid_historical 'Configure Druid Historical' do
  if manager_services['druid-historical']
    name node['hostname']
    cdomain node['redborder']['cdomain']
    ipaddress node['ipaddress_sync']
    memory_kb node['redborder']['memory_services']['druid-historical']['memory']
    maxsize node['redborder']['manager']['hd_services_current']['druid-historical'].to_i
    cpu_num node['cpu']['total'].to_i
    action :add
  else
    action :remove
  end
end

rb_druid_indexer_config 'Configure Rb Druid Indexer' do
  if manager_services['rb-druid-indexer']
    zk_hosts node['redborder']['managers_per_services']['zookeeper']
    tasks node.default['redborder']['druid-indexer-tasks']
    action :add
  else
    action :remove
  end
end

druid_indexer 'Configure Druid Indexer' do
  if manager_services['druid-indexer']
    name node['hostname']
    cdomain node['redborder']['cdomain']
    ipaddress node['ipaddress_sync']
    memory_kb node['redborder']['memory_services']['druid-indexer']['memory']
    cpu_num node['cpu']['total'].to_i
    tasks node.default['redborder']['druid-indexer-tasks']
    s3_secrets s3_secrets
    action :add
  else
    action :remove
  end
end

druid_router 'Configure Druid Router' do
  if manager_services['druid-router']
    name node['hostname']
    cdomain node['redborder']['cdomain']
    memory_kb node['redborder']['memory_services']['druid-router']['memory']
    cpu_num node['cpu']['total'].to_i
    ipaddress node['ipaddress_sync']
    action :add
  else
    action :remove
  end
end

memcached_config 'Configure Memcached' do
  if manager_services['memcached']
    ipaddress node['ipaddress_sync']
    action :add
  else
    action :remove
  end
end

geoip_config 'Configure GeoIP' do
  user_id node['redborder']['geoip_user']
  license_key node['redborder']['geoip_key']
  action :add
end

snmp_config 'Configure snmp' do
  if manager_services['snmp']
    hostname node['hostname']
    cdomain node['redborder']['cdomain']
    trap_sensors node.run_state['sensors_info_all']['trap-sensor']
    action :add
  else
    action :remove
  end
end

rbmonitor_config 'Configure redborder-monitor' do
  if manager_services['redborder-monitor']
    name node['hostname']
    device_nodes node.run_state['sensors_info_all']['device-sensor']
    snmp_nodes node.run_state['sensors_info_all']['snmp-sensor']
    redfish_nodes node.run_state['sensors_info_all']['redfish-sensor']
    ipmi_nodes node.run_state['sensors_info_all']['ipmi-sensor']
    http_agent_nodes node.run_state['sensors_info_all']['http_agent-sensor']
    flow_nodes node.run_state['sensors_info_all']['flow-sensor']
    vmware_exsi_nodes node.run_state['sensors_info_all']['vmware-exsi-sensor']
    vmware_exsi_vm_nodes node.run_state['sensors_info_all']['vmware-exsi-vm-sensor']
    managers node['redborder']['managers_list']
    proxy_nodes node.run_state['sensors_info_all']['proxy-sensor']
    cluster node['redborder']['cluster_info']
    hostip node['redborder']['cluster_info'][name]['ip']
    # Status of redborder-monitor (errors per sensor) for Monitor of the webui, only in the sync network
    ipc_address "#{node['ipaddress_sync']}:8480" if node['ipaddress_sync']
    action :add
  else
    action :remove
  end
end

# rb-scanner engine (redborder-scanner): the webui runs it on the manager to
# scan from the scanner sensors that hang from a domain (no daemon)
rbscanner_config 'Configure redborder-scanner' do
  engine_group 'webui'
  if manager_services['webui']
    action :add
  else
    action :remove
  end
end

nginx_config 'Configure Nginx' do
  if manager_services['nginx']
    cdomain node['redborder']['cdomain']
    action :add
  else
    action :remove
  end
end

nginx_config 'Configure Nginx Chef' do
  if manager_services['nginx'] && node['redborder']['erchef']['hosts'] && !node['redborder']['erchef']['hosts'].empty?
    erchef_hosts node['redborder']['erchef']['hosts']
    cdomain node['redborder']['cdomain']
    service_name 'erchef'
    action [:configure_certs, :add_erchef]
  else
    action :nothing
  end
end

nginx_config 'Configure Nginx aioutliers' do
  if manager_services['nginx'] && node['redborder']['rb-aioutliers']['hosts'] && !node['redborder']['rb-aioutliers']['hosts'].empty?
    aioutliers_hosts node['redborder']['rb-aioutliers']['hosts']
    service_name 'rb-aioutliers'
    action [:configure_certs, :add_aioutliers]
  elsif manager_services['nginx']
    action :remove_aioutliers
  else
    action :nothing
  end
end

# The mail gateways query rb-reputation and sync their cache through nginx
nginx_config 'Configure Nginx rb-reputation' do
  if manager_services['nginx'] && node['redborder']['rb-reputation']['hosts'] && !node['redborder']['rb-reputation']['hosts'].empty?
    reputation_hosts node['redborder']['rb-reputation']['hosts']
    # Only the registered mail gateways, by their sensor_uuid (as http2k)
    reputation_sensors Array(node.run_state['sensors_info_all']['gateway-sensor']).map { |s| s.dig('redborder', 'sensor_uuid').to_s.strip }.reject(&:empty?).uniq.sort
    service_name 'rb-reputation'
    action [:configure_certs, :add_rb_reputation]
  elsif manager_services['nginx']
    action :remove_rb_reputation
  else
    action :nothing
  end
end

nginx_config 'Configure Nginx redborder-hub' do
  cdomain node['redborder']['cdomain']
  service_name 'redborder-hub'
  hub_hosts node['redborder']['redborder-hub']['hosts']
  hub_local_active manager_services['redborder-hub']
  if manager_services['nginx'] && node['redborder']['redborder-hub']['hosts'] && !node['redborder']['redborder-hub']['hosts'].empty?
    action [:configure_certs, :add_hub]
  elsif manager_services['nginx']
    action :remove_hub
  else
    action :nothing
  end
end

nginx_config 'Configure Nginx GRR' do
  cdomain node['redborder']['cdomain']
  service_name 'grr-adminui'
  grr_adminui_hosts node['redborder']['grr-adminui']['hosts']
  grr_local_active manager_services['grr-adminui']
  if manager_services['nginx'] && node['redborder']['grr-adminui']['hosts'] && !node['redborder']['grr-adminui']['hosts'].empty?
    action [:configure_certs, :add_grr]
  elsif manager_services['nginx']
    action :remove_grr
  else
    action :nothing
  end
end

aerospike_config 'Configure aerospike' do
  if manager_services['aerospike']
    ipaddress node['ipaddress_sync']
    aerospike_ips node['redborder']['aerospike']['ips']
    action :add
  else
    action :remove
  end
end

drill_secrets = {}

begin
  drill_secrets = data_bag_item('passwords', 'drill').to_hash
rescue
  drill_secrets = {}
end

drill_config 'Configure drill' do
  s3_malware_secrets s3_malware_secrets
  s3_host s3_secrets['s3_host']
  cdomain node['redborder']['cdomain']
  ipaddress_sync node['ipaddress_sync']
  drill_secrets drill_secrets
  if manager_services['drill']
    action :add
  else
    action :remove
  end
end

webui_config 'Configure WebUI' do
  if manager_services['webui']
    hostname node['hostname']
    memcached_servers node['redborder']['managers_per_services']['memcached']
    memory_kb node['redborder']['memory_services']['webui']['memory']
    cdomain node['redborder']['cdomain']
    port node['redborder']['webui']['port']
    webui_version node['redborder']['webui']['version']
    redborder_version node['redborder']['repo']['version']
    user_sensor_map user_sensor_map_data
    s3_secrets s3_secrets
    s3_malware_secrets s3_malware_secrets
    aerospike_ips node['redborder']['aerospike']['ips']
    aerospike_port node['aerospike']['port']
    drill_port node['drill']['port']
    managers node['redborder']['managers_list']
    action [:add, :configure_rsa]
  else
    action :remove
  end
end

webui_config 'Configure Nginx WebUI' do
  if manager_services['nginx'] && node['redborder']['webui']['hosts'] && !node['redborder']['webui']['hosts'].empty?
    hosts node['redborder']['webui']['hosts']
    cdomain node['redborder']['cdomain']
    port node['redborder']['webui']['port']
    action [:configure_certs, :add_webui_conf_nginx]
  else
    action :nothing
  end
end

http2k_config 'Configure Http2k' do
  if manager_services['http2k']
    domain node['redborder']['cdomain']
    kafka_hosts node['redborder']['managers_per_services']['kafka']
    memory node['redborder']['memory_services']['http2k']['memory']
    port node['redborder']['http2k']['port']
    proxy_nodes node.run_state['sensors_info']['proxy-sensor']
    ips_nodes node.run_state['sensors_info']['ips-sensor']
    ipsv2_nodes node.run_state['sensors_info']['ipsv2-sensor']
    ipsg_nodes node.run_state['sensors_info']['ipsg-sensor']
    ipscp_nodes node.run_state['sensors_info']['ipscp-sensor']
    intrusion_nodes node.run_state['sensors_info']['intrusion-sensor']
    intrusioncp_nodes node.run_state['sensors_info']['intrusioncp-sensor']
    gateway_nodes node.run_state['sensors_info']['gateway-sensor']
    organizations node.run_state['organizations']
    locations_list node['redborder']['locations']
    action :add
  else
    action :remove
  end
end

nginx_config 'Configure Nginx Http2k' do
  if manager_services['nginx'] && node['redborder']['http2k']['hosts'] && !node['redborder']['http2k']['hosts'].empty?
    http2k_hosts node['redborder']['http2k']['hosts']
    http2k_port node['redborder']['http2k']['port']
    cdomain node['redborder']['cdomain']
    service_name 'http2k'
    action [:configure_certs, :add_http2k]
  elsif manager_services['nginx']
    action :remove_http2k
  else
    action :nothing
  end
end

rb_netflow2kafka_config 'Configure redborder-netflow2kafka' do
  if manager_services['redborder-netflow2kafka']
    sensors node.run_state['sensors_info']['flow-sensor']
    memory node['redborder']['memory_services']['redborder-netflow2kafka']['memory']
    action :add
  else
    action :remove
  end
end

# With a virtual ip, redborder-sflow2kafka listens on all the addresses to receive the flows sent to it
sflow2kafka_ip = '0.0.0.0' if node.run_state.dig('virtual_ips', 'external', 'redborder-sflow2kafka', 'ip')

rb_sflow2kafka_config 'Configure redborder-sflow2kafka' do
  if manager_services['redborder-sflow2kafka']
    sensors node.run_state['sensors_info']['flow-sensor']
    kafka_hosts node['redborder']['managers_per_services']['kafka']
    sflow2kafka_ip sflow2kafka_ip || node['ipaddress']
    memory node['redborder']['memory_services']['redborder-sflow2kafka']['memory']
    action :add
  else
    action :remove
  end
end

redis_secrets = {}

begin
  redis_secrets = data_bag_item('passwords', 'redis').to_hash
rescue
  redis_secrets = {}
end

redis_config 'Configure redis' do
  if manager_services['redis']
    redis_hosts node['redborder']['managers_per_services']['redis']
    redis_secrets redis_secrets
    cdomain node['redborder']['cdomain']
    action :add
  else
    action :remove
  end
end

rb_alarm_engine_config 'Configure redBorder alarm engine' do
  if manager_services['redborder-alarm-engine']
    redis_password redis_secrets['pass'] unless redis_secrets.empty?
  else
    action :remove
  end
end

cluster_uuid_db = {}

begin
  cluster_uuid_db = data_bag_item('rBglobal', 'cluster')
rescue
  cluster_uuid_db = {}
end

rb_license_config 'Configure redBorder License' do
  if manager_services['redborder-license']
    cluster_uuid cluster_uuid_db['uuid'] unless cluster_uuid_db.empty?
    node_id node['hostname']
    redis_password redis_secrets['pass'] unless redis_secrets.empty?
  else
    action :remove
  end
end

airflow_secrets = {}

begin
  airflow_secrets = data_bag_item('passwords', 'db_airflow').to_hash
rescue
  airflow_secrets = {}
end

airflow_managed_services = %w(
  airflow-scheduler
  airflow-webserver
  airflow-dag-processor
  airflow-triggerer
)

if manager_services.values_at(*airflow_managed_services).compact.any?
  %w(
    airflow-celery-worker
    airflow-scheduler
    airflow-webserver
    airflow-dag-processor
    airflow-triggerer
  ).each do |svc|
    service svc do
      supports status: true, start: true, restart: true, reload: true
      action :nothing
    end
  end

  airflow_common 'Configure Airflow Common resources' do
    airflow_secrets airflow_secrets
    ipaddress_mgt node['ipaddress']
    airflow_port node['airflow']['web_port']
    cdomain node['redborder']['cdomain']
    redis_hosts node['redborder']['managers_per_services']['redis']
    redis_port node['redis']['port']
    redis_secrets redis_secrets
    logstash_hosts node['redborder']['managers_per_services']['redborder-vortex']
    airflow_webserver_hosts node['redborder']['managers_per_services']['airflow-webserver']
    cpu_cores node['cpu']['total'].to_i
    ram_memory_kb node['memory']['total'].to_i
    enables_celery_worker enables_celery_worker
    malware_access_key s3_malware_secrets['s3_malware_access_key_id'] unless s3_malware_secrets['s3_malware_access_key_id'].nil?
    malware_secret_key s3_malware_secrets['s3_malware_secret_key_id'] unless s3_malware_secrets['s3_malware_secret_key_id'].nil?
    action :add

    %w(
      airflow-celery-worker
      airflow-scheduler
      airflow-webserver
      airflow-dag-processor
      airflow-triggerer
    ).each do |svc|
      should_notify = (svc == 'airflow-celery-worker' ? enables_celery_worker : manager_services[svc])
      notifies :restart, "service[#{svc}]", :delayed if should_notify
    end
  end
end

airflow_scheduler 'Configure Airflow Scheduler' do
  if manager_services['airflow-scheduler']
    ipaddress_sync node['ipaddress_sync']
    scheduler_port node['airflow']['scheduler_port']
    action :add
  else
    action :remove
  end
end

airflow_dag_processor 'Configure Airflow Dag Processor' do
  if manager_services['airflow-dag-processor']
    ipaddress_sync node['ipaddress_sync']
    dag_processor_port node['airflow']['dag_processor_port']
    action :add
  else
    action :remove
  end
end

airflow_triggerer 'Configure Airflow Triggerer' do
  if manager_services['airflow-triggerer']
    ipaddress_sync node['ipaddress_sync']
    triggerer_port node['airflow']['triggerer_port']
    action :add
  else
    action :remove
  end
end

airflow_webserver 'Configure Airflow Webserver' do
  if manager_services['airflow-webserver']
    ipaddress_mgt node['ipaddress']
    web_port node['airflow']['web_port']
    action :add
  else
    action :remove
  end
end

unless manager_services.values_at(*airflow_managed_services).compact.any?
  airflow_common 'Delete Airflow Common resources' do
    action :remove
  end
end

cape_config 'Configure cape' do
  if manager_services['cape-rooter'] && manager_services['cape-processor'] && manager_services['cape'] && manager_services['cape-web']
    ipaddress_sync node['ipaddress_sync']
    cape_interface_ip node['cape']['interface_ip']
    cape_interface node['cape']['interface']
    cape_web_ip node['cape']['web_ip']
    cape_web_port node['cape']['web_port']
    cape_result_server_ip node['cape']['result_server_ip']
    cape_result_server_port node['cape']['result_server_port']
    cape_min_freespace node['cape']['min_freespace']
    action :add
  else
    action :remove
  end
end

# logstash has been replaced by redborder-vortex: clean up nodes upgraded from older versions
service 'logstash' do
  ignore_failure true
  action [:stop, :disable]
  only_if 'rpm -q logstash'
end

%w(logstash logstash-rules redborder-logstash-plugins).each do |pkg|
  dnf_package pkg do
    action :remove
    # rpm -q matches the package name, not Provides (redborder-vortex Provides: logstash)
    only_if "rpm -q #{pkg}"
  end
end

%w(/etc/logstash /etc/systemd/system/logstash.service.d).each do |dir|
  directory dir do
    recursive true
    action :delete
  end
end

file '/etc/logrotate.d/logstash' do
  action :delete
end

# Configure redborder-vortex
if manager_services['redborder-vortex']
  split_intrusion = (optional_data_bag_item('rBglobal', 'splitintrusion') || {})['logstash'] || false
end

rb_vortex_config 'Configure redborder-vortex' do
  if manager_services['redborder-vortex'] && node.run_state['pipelines'] && !node.run_state['pipelines'].empty?
    cdomain node['redborder']['cdomain']
    s3_port node['seaweedfs']['s3_port']
    flow_nodes node.run_state['flow_sensors_info']
    ipaddress_sync node['ipaddress_sync']
    # Read once in prepare_system (all_roles): kafka does not load every role again
    namespaces node.run_state['namespaces'] if respond_to?(:namespaces)
    vault_nodes node.run_state['sensors_info_all']['vault-sensor']
    gateway_nodes node.run_state['sensors_info_all']['gateway-sensor']
    proxy_nodes node.run_state['sensors_info_all']['proxy-sensor']
    scanner_nodes node.run_state['sensors_info_all']['scanner-sensor']
    device_nodes node.run_state['sensors_info_all']['device-sensor']
    snmp_nodes node.run_state['sensors_info_all']['snmp-sensor']
    redfish_nodes node.run_state['sensors_info_all']['redfish-sensor']
    trap_nodes node.run_state['sensors_info_all']['trap-sensor']
    ips_nodes node.run_state['ips_sensors_info']
    mobility_nodes node.run_state['mobility_sensors_info']
    monitor_nodes node.run_state['monitors_sensors_info']
    intrusion_incidents_priority_filter node['redborder']['intrusion_incidents_priority_filter']
    vault_incidents_priority_filter node['redborder']['vault_incidents_priority_filter']
    malware_score_threshold node['redborder']['manager']['malware']['threshold'].to_i
    malware_incidents_priority node['redborder']['manager']['malware']['incidents_priority']
    mail_incidents [true, 'true', '1'].include?(node['redborder']['manager']['malware']['mail_incidents'])
    mail_incidents_priority node['redborder']['manager']['malware']['mail_incidents_priority'].to_s.empty? ? 'high' : node['redborder']['manager']['malware']['mail_incidents_priority'].to_s
    reputation_managers node['redborder']['managers_per_services']['rb-reputation']
    vortex_pipelines node.run_state['pipelines']
    split_intrusion_vortex split_intrusion
    flow_nodes_without_proxy node.run_state['cluster_sensors_info']['flow-sensor']
    flow_nodes_with_proxy node.run_state['sensors_info_childs_proxy']['flow-sensor']
    redis_hosts node['redborder']['managers_per_services']['redis']
    redis_port node['redis']['port']
    redis_secrets redis_secrets
    s3_malware_secrets s3_malware_secrets
    clamscan_enabled manager_services['clamav']
    action :add
  else
    action :remove
  end
end

yara_config 'yara' do
  action [:add]
end

# redborder-syslog2kafka receives the syslog of the vault sensors on 514 and rsyslog keeps only the local events
# (alarms, inventory, backup jobs and cep) on 127.0.0.1:514. rsyslog goes first: it restarts at the end of
# its action, freeing 514 before redborder-syslog2kafka starts
rsyslog_config 'Configure rsyslog' do
  if manager_services['rsyslog']
    vault_nodes node.run_state['sensors_info_all']['vault-sensor'] + node.run_state['sensors_info_all']['cep-sensor']
    ips_nodes node.run_state['sensors_info_all']['ips-sensor'] + node.run_state['sensors_info_all']['ipsv2-sensor'] + node.run_state['sensors_info_all']['ipscp-sensor']
    remote_input !manager_services['redborder-syslog2kafka']
    action :add
  else
    action :remove
  end
end

# With a virtual ip (on lo of every manager running the service, for the LVS DR balancing),
# redborder-syslog2kafka also listens on it. Never on 0.0.0.0: rsyslog keeps 127.0.0.1:514
syslog2kafka_vip = virtual_ips.dig('external', 'redborder-syslog2kafka')
syslog2kafka_bind_ips = [node['ipaddress']]
syslog2kafka_bind_ips << syslog2kafka_vip['ip'] if syslog2kafka_vip && syslog2kafka_vip['virtual'] && syslog2kafka_vip['enable']

rb_syslog2kafka_config 'Configure redborder-syslog2kafka' do
  if manager_services['redborder-syslog2kafka']
    vault_nodes node.run_state['sensors_info_all']['vault-sensor']
    bind_ips syslog2kafka_bind_ips
    memory node['redborder']['memory_services']['redborder-syslog2kafka']['memory']
    action [:add]
  else
    action [:remove]
  end
end

rbnmsp_config 'Configure redborder-nmsp' do
  if manager_services['redborder-nmsp']
    memory node['redborder']['memory_services']['redborder-nmsp']['memory']
    proxy_nodes node.run_state['sensors_info_all']['proxy-sensor']
    flow_nodes node.run_state['cluster_sensors_info']['flow-sensor']
    hosts node['redborder']['zookeeper']['zk_hosts']
    action [:add, :configure_keys]
  else
    action :remove
  end
end

n2klocd_config 'Configure n2klocd' do
  if manager_services['n2klocd']
    mse_nodes node.run_state['sensors_info_all']['mse-sensor']
    meraki_nodes node.run_state['sensors_info_all']['meraki-sensor']
    n2klocd_managers node['redborder']['managers_per_services']['n2klocd']
    memory node['redborder']['memory_services']['n2klocd']['memory']
    action :add
  else
    action :remove
  end
end

rbale_config 'Configure redborder-ale' do
  if manager_services['redborder-ale']
    ale_nodes node.run_state['sensors_info_all']['ale-sensor']
    action :add
  else
    action :remove
  end
end

rb_reputation_config 'Configure rb-reputation' do
  if manager_services['rb-reputation']
    memory node['redborder']['memory_services']['rb-reputation']['memory']
    aerospike_ips node['redborder']['aerospike']['ips']
    action :add
  else
    action :remove
  end
end

# rb-logstatter read the logstash API, which no longer exists with redborder-vortex
rblogstatter_config 'Configure redborder-logstatter' do
  action :remove
end

rb_arubacentral_config 'Configure rb-arubacentral' do
  if manager_services['rb-arubacentral']
    arubacentral_nodes node.run_state['sensors_info_all']['arubacentral-sensor']
    flow_nodes node.run_state['sensors_info_all']['flow-sensor']
    action :add
  else
    action :remove
  end
end

# freeradius_config 'Configure radiusd' do
#   flow_nodes node.run_state['sensors_info_all']['flow-sensor']
#   action (manager_services['radiusd'] ? [:config_common, :config_manager] : :remove)
# end

rbaioutliers_config 'Configure rb-aioutliers' do
  if manager_services['rb-aioutliers']
    s3_secrets s3_secrets
    action :add
  else
    action :remove
  end
end

# Per-installation hub tokens (generated by rb_configure_leader.sh / rb_create_hub_secrets.sh):
# auth_token is only readable by managers (passwords bag), registration_token is
# readable by proxies (rBglobal bag) so their satellites can enrol
hub_secrets = {}
begin
  hub_secrets = data_bag_item('passwords', 'hub').to_hash
rescue
  hub_secrets = {}
end

hub_registration = {}
begin
  hub_registration = data_bag_item('rBglobal', 'hub').to_hash
rescue
  hub_registration = {}
end

rbhub_config 'Configure redborder-hub' do
  cdomain node['redborder']['cdomain']
  auth_token hub_secrets['auth_token'].to_s
  registration_token hub_registration['registration_token'].to_s
  hub_hosts node['redborder']['redborder-hub']['hosts']
  if manager_services['redborder-hub']
    action :add
  else
    action :remove
  end
end

rbcep_config 'Configure redborder-cep' do
  if manager_services['redborder-cep']
    flow_nodes node.run_state['sensors_info_all']['flow-sensor']
    vault_nodes node.run_state['sensors_info_all']['vault-sensor']
    ips_nodes node.run_state['sensors_info_all']['ips-sensor'] + node.run_state['sensors_info_all']['ipsv2-sensor'] + node.run_state['sensors_info_all']['ipscp-sensor']
    action :add
  else
    action :remove
  end
end

mem2incident_config 'Configure redborder-mem2incident' do
  if manager_services['redborder-mem2incident']
    cdomain node['redborder']['cdomain']
    redis_hosts node['redborder']['managers_per_services']['redis']
    redis_port node['redis']['port']
    redis_secrets redis_secrets
    auth_token node.run_state['auth_token']
    action :add
  else
    action :remove
  end
end

redborder_agents_secrets = (optional_data_bag_item('passwords', 'redborder_agents') || {}).to_hash

rb_agents_config 'Configure redborder-agents' do
  if manager_services['redborder-agents']
    ipaddress node['ipaddress_sync']
    model redborder_agents_secrets['model']
    anthropic_api_key redborder_agents_secrets['anthropic_api_key']
    gemini_api_key redborder_agents_secrets['gemini_api_key']
    ollama_base_url redborder_agents_secrets['ollama_base_url']
    openai_api_key redborder_agents_secrets['openai_api_key']
    action :add
  else
    action :remove
  end
end

rb_postfix_config 'Configure postfix' do
  if manager_services['postfix']
    action :add
  else
    action :remove
  end
end

rb_clamav_config 'Configure ClamAV' do
  if manager_services['clamav']
    action :add
  else
    action :remove
  end
end

rb_chrony_config 'Configure Chrony' do
  if manager_services['chrony']
    ntp_servers node['redborder']['ntp']['servers']
    action :add
  else
    action :remove
  end
end

# It has the S3 keys: only root
template '/root/.s3cfg_initial' do
  source 's3cfg_initial.erb'
  cookbook 'seaweedfs'
  owner 'root'
  group 'root'
  mode '0600'
  sensitive true
  variables(
    s3_user: s3_secrets['s3_access_key_id'],
    s3_password: s3_secrets['s3_secret_key_id'],
    s3_endpoint: s3_secrets['s3_host'],
    cdomain: node['redborder']['cdomain']
  )
  action :create
  only_if do
    s3_secrets['s3_access_key_id'] && !s3_secrets['s3_access_key_id'].empty? &&
      s3_secrets['s3_secret_key_id'] && !s3_secrets['s3_secret_key_id'].empty? &&
      s3_secrets['s3_host'] && !s3_secrets['s3_host'].empty? &&
      node['redborder']['cdomain'] && !node['redborder']['cdomain'].empty?
  end
end

# Allow only s3 onpremise nodes for now..
# All the managers with s3 form one SeaweedFS cluster
node.run_state['retired_member_ips'] = retired_member_ips
seaweedfs_config 'Configure S3 (seaweedfs)' do
  managers_with_s3 node['redborder']['managers_per_services']['s3']
  cluster_info node['redborder']['cluster_info'].to_hash if node['redborder']['cluster_info']
  topology_degraded node.run_state['topology_degraded']
  # Masters and replication only shrink on their own for retired managers
  retired_ips node.run_state['retired_member_ips']
  ipaddress node['ipaddress_sync']
  access_key_id s3_secrets['s3_access_key_id']
  secret_key_id s3_secrets['s3_secret_key_id']
  malware_access_key_id s3_malware_secrets['s3_malware_access_key_id'] unless s3_malware_secrets['s3_malware_access_key_id'].nil?
  malware_secret_key_id s3_malware_secrets['s3_malware_secret_key_id'] unless s3_malware_secrets['s3_malware_secret_key_id'].nil?
  if manager_services['s3'] && external_services&.dig('s3') == 'onpremise'
    action [:add, :add_malware]
  elsif !external_services.nil?
    action :remove
  else
    Chef::Log.warn('Skipped SeaweedFS removal/deregistration due to missing external_services data')
    action :nothing
  end
end

# Config-backup transfer target for redborder-webui's BackupPolicy
# (transfer_method: 'ftp') -- a network device pushes its config here.
# The FTP firewall ports are gated on manager_services['ftp'] inside
# cookbook-rb-firewall's own provider (it already receives manager_services
# via rb_firewall_config above), not here.
vsftpd_config 'Configure FTP backup transfer' do
  action(manager_services['ftp'] ? :add_ftp : :remove_ftp)
end

# Must run after vsftpd_config above, which is what actually creates
# ftp_upload_dir/incoming -- rb_selinux_config's restorecon needs that path
# to already exist.
rb_selinux_config 'Configure FTP SELinux labeling' do
  action(manager_services['ftp'] ? :add_ftp : :remove_ftp)
end

# Configure secor service for backup kafka data in case of data lose and for view raw vault data
secor_config 'Configure Secor Service' do
  if manager_services['secor'] || manager_services['secor-vault']
    kafka_hosts node['redborder']['managers_per_services']['kafka']
    zk_hosts node['redborder']['zookeeper']['zk_hosts']
    manager_services manager_services
    s3_server s3_secrets['s3_host']
    s3_hostname s3_secrets['s3_host']
    s3_user s3_secrets['s3_access_key_id']
    s3_pass s3_secrets['s3_secret_key_id']
    s3_bucket 'bucket'
    s3_port node['seaweedfs']['s3_port']
    action :add
  else
    action :remove
  end
end

rbcgroup_config 'Configure cgroups' do
  check_cgroups node.run_state['cluster_installed']
  action :add
end

# First configure the cert for the service before configuring nginx
nginx_config 'Configure Nginx S3 certs' do
  if manager_services['nginx'] && node['redborder']['s3']['s3_hosts'] && !node['redborder']['s3']['s3_hosts'].empty?
    service_name 's3'
    cdomain node['redborder']['cdomain']
    action :configure_certs
  else
    action :nothing
  end
end

# Configure Nginx s3 onpremise nodes for now..
seaweedfs_config 'Configure Nginx S3 (seaweedfs)' do
  if manager_services['s3'] && external_services&.dig('s3') == 'onpremise'
    s3_hosts node['redborder']['s3']['s3_hosts']
    action [:add_s3_conf_nginx]
  elsif !manager_services['s3'] && manager_services['nginx']
    s3_hosts node['redborder']['s3']['s3_hosts']
    action [:add_s3_conf_nginx]
  else
    action :nothing
  end
end

grr_config 'Configure GRR' do
  if manager_services['grr-fleetspeak'] && manager_services['grr-adminui'] && manager_services['grr-frontend'] && manager_services['grr-worker']
    mysql_host                        node['redborder']['grr']['mysql']['host']
    mysql_port                        node['redborder']['grr']['mysql']['port']
    max_allowed_packet                node['redborder']['grr']['mysql']['max_allowed_packet']
    log_bin_trust_function_creators   node['redborder']['grr']['mysql']['log']
    grr_database                      node['redborder']['grr']['mysql']['grr_database']
    fleetspeak_database               node['redborder']['grr']['mysql']['fleetspeak_database']
    fleetspeak_port                   node['redborder']['grr']['fleetspeak']['port']
    hostname                          node['redborder']['grr']['hostname']
    adminui_port                      node['redborder']['grr']['adminui']['port']
    adminui_url                       node['redborder']['grr']['adminui']['external_url']
    frontend_port                     node['redborder']['grr']['frontend']['port']
    frontend_url                      node['redborder']['grr']['frontend']['external_url']
    fleetspeak_https_listen           node['redborder']['grr']['fleetspeak']['https_listen']
    fleetspeak_admin_listen           node['redborder']['grr']['fleetspeak']['admin_listen']
    fleetspeak_grr_listen             node['redborder']['grr']['fleetspeak']['grr_listen']
    fleetspeak_cert_dir               node['redborder']['grr']['fleetspeak']['cert_dir']
    config_dir                        node['redborder']['grr']['paths']['config_dir']
    server_local_yaml                 node['redborder']['grr']['paths']['server_local_yaml']
    fleetspeak_dir                    node['redborder']['grr']['paths']['fleetspeak_dir']
    config_updater_bin                node['redborder']['grr']['paths']['config_updater_bin']
    grr_adminui_hosts                 node['redborder']['grr-adminui']['hosts']
    grr_fleetspeak_hosts              node['redborder']['grr-fleetspeak']['hosts']
    s3_secrets                        s3_secrets
    s3_host                           s3_secrets['s3_host']
    s3_bucket                         s3_secrets['s3_bucket']
    action :add
  else
    action :remove
  end
end

ssh_secrets = {}

begin
  ssh_secrets = data_bag_item('rBglobal', 'ssh')
rescue
  ssh_secrets = {}
end

directory '/root/.ssh' do
  owner 'root'
  group 'root'
  mode '0755'
  action :create
end

unless ssh_secrets.empty?
  template '/root/.ssh/authorized_keys' do
    source 'rsa.pub.erb'
    owner 'root'
    group 'root'
    mode '0600'
    retries 2
    variables(public_rsa: ssh_secrets['public_rsa'])
  end
end

begin
  rsa_pem = data_bag_item('certs', 'rsa_pem')
rescue
  rsa_pem = {}
end

unless rsa_pem.empty?
  template '/root/.ssh/rsa' do
    source 'rsa_cert.pem.erb'
    owner 'root'
    group 'root'
    mode '0600'
    retries 2
    variables(private_rsa: rsa_pem['private_rsa'])
  end
end

# Pending Changes..
# pending_changes==0 -> has changes to apply at next chef-client run
#  pending_changes==1 -> chef-client has to run once
#  pending_changes==2 -> chef-client has to run twice
#  .......
#  pending_changes==n -> chef-client has to run n times
#
node.normal['redborder']['pending_changes'] = node['redborder']['pending_changes'] > 0 ? node.normal['redborder']['pending_changes'].to_i - 1 : 0

execute 'force_chef_client_wakeup' do
  command '/usr/lib/redborder/bin/rb_wakeup_chef.sh'
  ignore_failure true
  if node['redborder']['pending_changes'].nil? || node['redborder']['pending_changes'] == 0
    action :nothing
  else
    action :run
  end
end

# Save current webui VIP for next run
val = virtual_ips.dig('external', 'nginx', 'ip')
node.normal['redborder']['previous_nginx_vip'] = val.is_a?(Hash) && val.empty? ? nil : val

# MOTD
cluster_uuid_db = {}

begin
  cluster_uuid_db = data_bag_item('rBglobal', 'cluster')
rescue
  cluster_uuid_db = {}
end

template '/etc/motd' do
  source 'motd.erb'
  owner 'root'
  group 'root'
  mode '0644'
  retries 2
  backup false
  variables(cluster_info: node['redborder']['cluster_info'],
            uuid: cluster_uuid_db['uuid'],
            manager_services: manager_services,
            cluster_finished: node.run_state['cluster_installed'])
end
