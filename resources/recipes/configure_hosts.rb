# Cookbook:: manager
# Recipe:: configure_hosts
# Copyright:: 2026, redborder
# License:: Affero General Public License, Version 3
#
# Name resolution of the cluster (it replaces Consul):
#   - <service>.service[.<cdomain>] and <node>.node[.<cdomain>] in /etc/hosts, managed
#     by rb_update_hosts.sh from /etc/redborder/cluster_hosts.json
#   - serf runs rb_update_hosts.sh when a manager joins, leaves or fails
#   - /etc/resolv.conf points to the upstream DNS servers

extend RbManager::Helpers

cdomain = node['redborder']['cdomain']

begin
  external_services = data_bag_item('rBglobal', 'external_services').to_hash
rescue StandardError
  external_services = nil
end
hosts_map = cluster_hosts_map(external_services)

file '/etc/redborder/cluster_hosts.json' do
  content Chef::JSONCompat.to_json_pretty(hosts_map)
  owner 'root'
  group 'root'
  mode '0644'
end

cookbook_file '/usr/lib/redborder/bin/rb_update_hosts.sh' do
  source 'rb_update_hosts.sh'
  cookbook 'rb-manager'
  owner 'root'
  group 'root'
  mode '0755'
end

execute 'Update cluster names in /etc/hosts' do
  command '/usr/lib/redborder/bin/rb_update_hosts.sh'
  not_if '/usr/lib/redborder/bin/rb_update_hosts.sh --check'
end

# Services running on this node, read by the other managers to build their
# /etc/hosts (see cluster_hosts_map). Saved at the end of the run, once the
# services have been configured and started
# (lambda: the helpers are not available inside the resource block)
active_services = -> { active_cluster_services }
ruby_block 'Save active services' do
  block do
    node.normal['redborder']['active_services'] = active_services.call
  end
  action :nothing
end

notify_group 'Save active services at the end of the run' do
  notifies :run, 'ruby_block[Save active services]', :delayed
  action :run
end

# Restart (not reload): on SIGHUP serf 0.7 replaces its tags with the ones of the
# configuration files (none), so the tags of /etc/serf/tags would be lost
execute 'restart_serf' do
  command 'systemctl restart serf'
  only_if 'systemctl is-active --quiet serf'
  action :nothing
end

cookbook_file '/etc/serf/02hosts_handlers.json' do
  source 'serf_hosts_handlers.json'
  cookbook 'rb-manager'
  owner 'root'
  group 'root'
  mode '0644'
  notifies :run, 'execute[restart_serf]', :delayed
end

# Upstream DNS
dns_servers = upstream_dns_servers
node.normal['redborder']['dns_servers'] = dns_servers unless dns_servers.empty?

template '/etc/resolv.conf' do
  source 'resolv.conf.erb'
  cookbook 'rb-manager'
  owner 'root'
  group 'root'
  mode '0644'
  variables(cdomain: cdomain, dns_servers: dns_servers)
end

template '/etc/sysconfig/network' do
  source 'sysconfig_network.erb'
  cookbook 'rb-manager'
  owner 'root'
  group 'root'
  mode '0644'
  variables(cdomain: cdomain, dns_servers: dns_servers)
end

# This manager is part of a configured cluster: new managers join it as followers
# (rb_bootstrap.sh). It replaces the old consul=ready tag.
execute 'Set serf tag cluster=ready' do
  command 'serf tags -set cluster=ready'
  not_if 'jq -e \'.cluster == "ready"\' /etc/serf/tags'
end

# Migration: remove Consul. Only when every manager resolves the cluster names
# without it (all of them have the tag cluster=ready): the ones that have not run
# chef-client yet still use the Consul DNS
consul_removable = -> { all_managers_cluster_ready? }

execute 'Delete serf tag consul' do
  command 'serf tags -delete consul'
  only_if 'jq -e \'has("consul")\' /etc/serf/tags'
  only_if { consul_removable.call }
end

service 'consul' do
  action [:stop, :disable]
  only_if { ::File.exist?('/usr/lib/systemd/system/consul.service') && consul_removable.call }
end

dnf_package 'consul' do
  action :remove
  only_if { consul_removable.call }
end

%w(/etc/consul /var/lib/consul /tmp/consul).each do |dir|
  directory dir do
    recursive true
    action :delete
    only_if { consul_removable.call }
  end
end
