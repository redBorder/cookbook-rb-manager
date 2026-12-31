module RbManager
  module Helpers
    # Every role of the Chef server, read once per chef run (node.run_state).
    #
    # Loading the roles one by one took about 30 s with 400 roles, and three
    # helpers did it in every run (get_orgs, get_namespaces,
    # get_user_sensor_map). One search returns the same roles (erchef reads
    # them from its database) in less than a second. Chef::Role.list says which
    # roles exist: a role the search does not return (search index behind or
    # down) is loaded by itself, so the list is never shorter than before.
    def all_roles
      node.run_state['all_roles'] ||= begin
        names = Chef::Role.list.keys
        found = {}
        begin
          Chef::Search::Query.new.search(:role, '*:*') { |role| found[role.name] = role }
        rescue StandardError => e
          Chef::Log.warn("[all_roles] Role search failed, loading every role: #{e.message}")
        end
        missing = names - found.keys
        Chef::Log.warn("[all_roles] #{missing.size} roles not found by the search, loading them") unless missing.empty?
        names.filter_map { |name| found[name] || load_role(name) }
      end
    end

    def load_role(name)
      Chef::Role.load(name)
    rescue StandardError
      Chef::Log.error("[all_roles] Failed to load role: #{name}")
      nil
    end
  end
end
