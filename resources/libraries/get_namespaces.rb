module RbManager
  module Helpers
    def get_namespaces
      namespaces = []
      all_roles.each do |ro|
        next unless ro.override_attributes['redborder'] && ro.override_attributes['redborder']['namespace'] && ro.override_attributes['redborder']['namespace_uuid'] && !ro.override_attributes['redborder']['namespace_uuid'].empty?

        namespaces.push(ro.override_attributes['redborder']['namespace_uuid'])
      end

      namespaces.uniq
    end
  end
end
