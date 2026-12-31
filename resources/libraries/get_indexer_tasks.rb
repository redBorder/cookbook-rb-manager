module RbManager
  module Helpers
    def get_indexer_tasks
      kafka_brokers = node['redborder']['managers_per_services']['kafka']
      kafka_brokers = kafka_brokers.map { |broker| "#{broker}.node:9092" }
      namespaces = node.run_state['namespaces']

      base_tasks = [
        { task_name: 'rb_state', feed: 'rb_state_post' },
        { task_name: 'rb_flow', feed: 'rb_flow_post' },
        { task_name: 'rb_event', feed: 'rb_event_post' },
        { task_name: 'rb_monitor', feed: 'rb_monitor_post' },
        { task_name: 'rb_vault', feed: 'rb_vault_post' },
        { task_name: 'rb_location', feed: 'rb_loc_post' },
        { task_name: 'rb_wireless', feed: 'rb_wireless' },
        { task_name: 'rb_malware', feed: 'rb_malware_post' },
        { task_name: 'rb_trap', feed: 'rb_trap_post' },
        { task_name: 'rb_ti', feed: 'rb_ti_post' },
      ]
      # Detections of redborder-cep: only when it runs in a manager of the cluster
      base_tasks << { task_name: 'rb_cep', feed: 'rb_cep_post' } unless Array(managers_per_service['redborder-cep']).empty?

      # This was an optimization: if there are no namespaces, monitor pipeline is not active in redborder-vortex.
      # In that case, we should read from the topic rb_monitor instead of rb_monitor_post.
      # But we want to keep topics consistent as in other modules and switching topics creates an error in indexer,
      # when the feed switches from rb_monitor to rb_monitor_post.
      base_tasks.flat_map do |task|
        default_task = { spec: task[:task_name], task_name: task[:task_name], namespace: '', feed: task[:feed], kafka_brokers: kafka_brokers }

        namespace_tasks = namespaces.map do |namespace|
          { spec: task[:task_name], task_name: task[:task_name] + '_' + namespace, namespace: namespace, feed: task[:feed] + '_' + namespace, kafka_brokers: kafka_brokers }
        end

        [default_task] + namespace_tasks
      end
    end
  end
end
