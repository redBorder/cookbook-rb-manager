module RbManager
  module Helpers
    # Node objects of the managers of the cluster, in member id (join) order: this order gives the
    # keepalived priorities, so it must not change when a search is incomplete. A member whose
    # node cannot be loaded is kept, as a node with the name and sync address of the last known
    # good list (keepalived and /etc/hosts only use those)
    def get_managers_all
      cluster_members['members'].map do |member|
        name = member['name']
        cluster_member_node(name) || begin
          stub = Chef::Node.new
          stub.name(name)
          stub.default['name'] = name
          stub.default['ipaddress_sync'] = member['ipaddress_sync']
          stub
        end
      end
    end
  end
end
