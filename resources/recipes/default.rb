# Cookbook:: manager
# Recipe:: default
# Copyright:: 2024, redborder
# License:: Affero General Public License, Version 3

# An install from before OpenBao: nothing is configured until rb_openbao_migrate.rb has moved its secrets
openbao_ready = begin
                  data_bag_item('rBglobal', 'openbao')['secrets'] == true
                rescue Net::HTTPClientException => e
                  raise unless e.response.code == '404'
                  false
                end
raise 'OpenBao is not set up on this cluster yet: run rb_openbao_migrate.rb on the leader' unless openbao_ready

# Locked after a reboot: the data bag key is not rendered into /run yet, encrypted data bags read as empty and the
# cookbooks would write configs with empty users and hosts. Stop before anything is written.
data_bag_key = '/etc/chef/encrypted_data_bag_secret'
if ::File.symlink?(data_bag_key) && !::File.size?(data_bag_key)
  raise 'OpenBao is locked on this manager (data bag key not rendered): unlock it; this Chef run changes nothing until then'
end

include_recipe 'rb-manager::prepare_system'
include_recipe 'rb-manager::openbao'
include_recipe 'rb-manager::harden_secrets'
include_recipe 'rb-manager::configure'
include_recipe 'rb-manager::configure_malware'
include_recipe 'rb-manager::configure_cron_tasks'
include_recipe 'rb-manager::configure_journald'
