module RbManager
  module Helpers
    def joinHostArray2port(hosts, port)
      hosts.map { |host| host << ':' << port.to_s }

      hosts
    end

    # Loads a data bag item that may not exist and returns nil when it does not.
    # Chef's data_bag_item logs an ERROR for any failure before it raises, also
    # when an optional item just does not exist, so every chef-client run showed
    # misleading errors. Other failures (no permission, server down) are still
    # logged as an error, and also return nil, as before.
    def optional_data_bag_item(bag, item)
      loaded = Chef::DataBagItem.load(bag, item) # rubocop:disable Chef/Modernize/DatabagHelpers
      return loaded unless encrypted?(loaded.raw_data)

      data_bag_item(bag, item)
    rescue Net::HTTPClientException => e
      return if e.response&.code == '404'

      Chef::Log.error("Failed to load data bag item #{bag}/#{item}: #{e.message}")
      nil
    rescue StandardError => e
      Chef::Log.error("Failed to load data bag item #{bag}/#{item}: #{e.message}")
      nil
    end
  end
end
