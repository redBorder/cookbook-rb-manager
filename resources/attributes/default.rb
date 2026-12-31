# general
default['redborder']['cdomain'] = 'redborder.cluster'
default['redborder']['organization_uuid'] = nil
default['redborder']['organizations'] = []
default['redborder']['locations'] = %w(namespace namespace_uuid organization organization_uuid service_provider service_provider_uuid deployment deployment_uuid market market_uuid campus campus_uuid building building_uuid floor floor_uuid)
default['redborder']['sso_enabled'] = '0'
default['redborder']['repo'] = {}
default['redborder']['repo']['version'] = nil

# s3
default['redborder']['uploaded_s3'] = false
default['redborder']['s3']['s3_hosts'] = []

# chef-client
default['chef-client']['interval'] = 300
default['chef-client']['splay'] = 100
default['chef-client']['options'] = ''

# kafka
default['redborder']['kafka']['port'] = 9092
default['redborder']['kafka']['logdir'] = '/var/log/kafka'
default['redborder']['kafka']['host_index'] = 0

# zookeeper
default['redborder']['zookeeper']['zk_hosts'] = ''
default['redborder']['zookeeper']['port'] = 2181

# http2k
default['redborder']['http2k']['port'] = 7980

# webui
default['redborder']['webui']['port'] = 8001
default['redborder']['webui']['hosts'] = []
default['redborder']['webui']['version'] = nil

# memcached
default['redborder']['memcached']['elasticache'] = false
default['redborder']['memcached']['server_list'] = []
default['redborder']['memcached']['options'] = ''
default['redborder']['memcached']['port'] = 11211

# redis
default['redis']['port'] = 26379
default['redis']['sentinel_port'] = 26380

# airflow
default['airflow']['web_port'] = 9191
default['airflow']['scheduler_port'] = 8793
default['airflow']['triggerer_port'] = 8794
default['airflow']['dag_processor_port'] = 8795

# aerospike
default['aerospike']['port'] = 3000
default['aerospike']['multicast'] = '239.1.99.222'

# cape
default['cape']['interface_ip'] = '192.168.122.1'
default['cape']['interface'] = 'virbr0'
default['cape']['web_ip'] = '0.0.0.0'
default['cape']['web_port'] = 8099
default['cape']['result_server_ip'] = '192.168.122.1'
default['cape']['result_server_port'] = 2042
default['cape']['min_freespace'] = 15000

# drill
default['drill']['port'] = 8047

# grr
default['redborder']['grr']['mysql']['host'] = '127.0.0.1'
default['redborder']['grr']['mysql']['port'] = 3306
default['redborder']['grr']['mysql']['max_allowed_packet'] = '64M'
default['redborder']['grr']['mysql']['log'] = 1
default['redborder']['grr']['mysql']['grr_database'] = 'grr'
default['redborder']['grr']['mysql']['fleetspeak_database'] = 'fleetspeak'
cdomain = node['redborder']['cdomain'] || 'redborder.cluster'
node_name = node['hostname']
default['redborder']['grr']['hostname'] = "#{node_name}.#{cdomain}"
default['redborder']['grr']['adminui']['port'] = 8002
default['redborder']['grr']['adminui']['external_url'] = "https://grr-adminui.#{cdomain}"
default['redborder']['grr']['frontend']['port'] = 8084
default['redborder']['grr']['frontend']['external_url'] = "http://grr-fleetspeak.#{cdomain}:8084"
default['redborder']['grr']['fleetspeak']['https_listen'] = '0.0.0.0:8443'
default['redborder']['grr']['fleetspeak']['admin_listen'] = 'localhost:6061'
default['redborder']['grr']['fleetspeak']['grr_listen'] = 'localhost:1138'
default['redborder']['grr']['fleetspeak']['cert_dir'] = '/opt/grr/venv/fleetspeak-server-bin/etc/fleetspeak-server'
default['redborder']['grr']['fleetspeak']['port'] = 8443
default['redborder']['grr']['paths']['config_dir'] = '/opt/grr'
default['redborder']['grr']['paths']['server_local_yaml'] = '/opt/grr/venv/install_data/etc/server.local.yaml'
default['redborder']['grr']['paths']['fleetspeak_dir'] = '/opt/grr/venv/fleetspeak-server-bin/etc/fleetspeak-server'
default['redborder']['grr']['paths']['config_updater_bin'] = '/opt/grr/venv/bin/grr_config_updater'

# redborder-hub
default['redborder']['redborder-hub']['registered'] = false
default['redborder']['redborder-hub']['port'] = 8010

# hard disk
default['redborder']['manager']['data_dev'] = {}
default['redborder']['manager']['data_dev']['root'] = '/dev/mapper/VolGroup-lv_root'
default['redborder']['manager']['data_dev']['raw'] = '/dev/mapper/vg_rbdata-lv_raw'
default['redborder']['manager']['data_dev']['aggregate'] = '/dev/mapper/vg_rbdata-lv_aggregated'
default['redborder']['manager']['hd_services'] = [
                                                  { 'name': 'kafka', 'count': 5, 'prefered': 'aggregate' },
                                                  { 'name': 'zookeeper', 'count': 1, 'prefered': 'aggregate' },
                                                  { 'name': 's3', 'count': 50, 'prefered': 'raw' },
                                                  { 'name': 'druid-historical', 'count': 50, 'prefered': 'raw' },
                                                  ]

default['redborder']['manager']['hd_services_current'] = {}

default['redborder']['memory_services'] = {}
default['redborder']['memory_services']['chef-server'] = { 'count': 25, 'memory': 0 }
default['redborder']['memory_services']['druid-broker'] = { 'count': 100, 'memory': 0 }
default['redborder']['memory_services']['druid-coordinator'] = { 'count': 30, 'memory': 0 }
default['redborder']['memory_services']['druid-historical'] = { 'count': 90, 'memory': 0 }
default['redborder']['memory_services']['druid-middlemanager'] = { 'count': 1000, 'memory': 0 }
default['redborder']['memory_services']['druid-overlord'] = { 'count': 20, 'memory': 0 }
default['redborder']['memory_services']['druid-indexer'] = { 'count': 130, 'memory': 0 }
default['redborder']['memory_services']['druid-router'] = { 'count': 20, 'memory': 0 }
default['redborder']['memory_services']['http2k'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['kafka'] = { 'count': 120, 'memory': 0, 'max_limit': 524288 }
default['redborder']['memory_services']['n2klocd'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redborder-netflow2kafka'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redborder-syslog2kafka'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['postgresql'] = { 'count': 25, 'memory': 0 }
default['redborder']['memory_services']['aerospike'] = { 'count': 50, 'memory': 0 }
default['redborder']['memory_services']['drill'] = { 'count': 20, 'memory': 0 }
default['redborder']['memory_services']['rb-aioutliers'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redborder-agents'] = { 'count': 5, 'memory': 0 }
default['redborder']['memory_services']['redborder-cep'] = { 'count': 80, 'memory': 0 }
default['redborder']['memory_services']['redborder-mem2incident'] = { 'count': 5, 'memory': 0 }
default['redborder']['memory_services']['redborder-nmsp'] = { 'count': 100, 'memory': 0 }
default['redborder']['memory_services']['webui'] = { 'count': 100, 'memory': 0 }
default['redborder']['memory_services']['zookeeper'] = { 'count': 40, 'memory': 0 }
default['redborder']['memory_services']['secor'] = { 'count': 30, 'memory': 0 }
default['redborder']['memory_services']['secor-vault'] = { 'count': 30, 'memory': 0 }
default['redborder']['memory_services']['redborder-sflow2kafka'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redis'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['airflow-scheduler'] = { 'count': 30, 'memory': 0 }
default['redborder']['memory_services']['airflow-webserver'] = { 'count': 50, 'memory': 0 }
default['redborder']['memory_services']['airflow-triggerer'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['airflow-dag-processor'] = { 'count': 20, 'memory': 0 }
default['redborder']['memory_services']['rb-reputation'] = { 'count': 30, 'memory': 0 }
default['redborder']['memory_services']['redborder-hub'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redborder-vortex'] = { 'count': 80, 'memory': 0 }
default['redborder']['memory_services']['memcached'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['s3'] = { 'count': 20, 'memory': 0 }
default['redborder']['memory_services']['nginx'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['rb-druid-indexer'] = { 'count': 20, 'memory': 0 }
default['redborder']['memory_services']['rb-logstatter'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['rb-workers'] = { 'count': 80, 'memory': 0 }
default['redborder']['memory_services']['redborder-dswatcher'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redborder-events-counter'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redborder-monitor'] = { 'count': 5, 'memory': 0 }
default['redborder']['memory_services']['sfacctd'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redborder-alarm-engine'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redborder-ale'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['redborder-scanner'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['rb-arubacentral'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['radiusd'] = { 'count': 10, 'memory': 0 }
default['redborder']['memory_services']['grr-fleetspeak'] = { 'count': 20, 'memory': 0 }
default['redborder']['memory_services']['grr-adminui'] = { 'count': 20, 'memory': 0 }
default['redborder']['memory_services']['grr-frontend'] = { 'count': 20, 'memory': 0 }
default['redborder']['memory_services']['grr-worker'] = { 'count': 20, 'memory': 0 }
# Excluded services: chef-client, chrony, rsyslog, snmpd, snmptrad, postfix, firewalld, consul,
# keepalived
# TODO: add malware services (cape)

# default attributes for managers_info, it would be rewriten with the cluster config
default['redborder']['cluster_info'] = {}
default['redborder']['cluster_info'][node['hostname']] = {}
default['redborder']['cluster_info'][node['hostname']]['ip'] = node['ipaddress']

default['redborder']['managers_per_services'] = {}

default['redborder']['managers_list'] = ['localhost']
default['redborder']['zookeeper_hosts'] = []

default['redborder']['memory_assigned'] = {}

# geoip has been removed because is not a service
# chef-server only stays enabled in the chef-server primary: prepare_system disables it in the
# other managers (#27577, only the primary runs erchef)
default['redborder']['services_group']['full'] = %w(chef-server zookeeper memcached rsyslog kafka redborder-vortex s3
                                                    druid-broker druid-historical druid-coordinator druid-router druid-indexer druid-overlord
                                                    postgresql nginx webui rb-workers redborder-netflow2kafka rb-druid-indexer redborder-monitor redborder-sflow2kafka redborder-syslog2kafka redis http2k
                                                    redborder-mem2incident redborder-alarm-engine redborder-license ftp)

default['redborder']['services_group']['custom'] = %w()
default['redborder']['services_group']['core'] = %w(chef-server s3 postgresql nginx)
default['redborder']['services_group']['chef'] = %w(chef-server)
default['redborder']['services_group']['kafka'] = %w(kafka)
default['redborder']['services_group']['historical'] = %w(druid-historical)
default['redborder']['services_group']['middlemanager'] = %w(druid-middlemanager)
default['redborder']['services_group']['broker'] = %w(druid-broker)
default['redborder']['services_group']['http2k'] = %w(http2k)
default['redborder']['services_group']['webui'] = %w(nginx webui rb-workers redborder-alarm-engine)
default['redborder']['services_group']['redborder-netflow2kafka'] = %w(redborder-netflow2kafka)
default['redborder']['services_group']['s3'] = %w(nginx s3)
default['redborder']['services_group']['postgresql'] = %w(postgresql)

default['redborder']['services'] = {}
default['redborder']['services']['airflow-scheduler']         = false
default['redborder']['services']['airflow-webserver']         = false
default['redborder']['services']['airflow-dag-processor']     = false
default['redborder']['services']['airflow-triggerer']         = false
default['redborder']['services']['aerospike']                 = false
default['redborder']['services']['cape-rooter']               = false
default['redborder']['services']['cape-processor']            = false
default['redborder']['services']['cape']                      = false
default['redborder']['services']['cape-web']                  = false
default['redborder']['services']['drill']                     = false
default['redborder']['services']['chef-client']               = true
default['redborder']['services']['chef-server']               = false
default['redborder']['services']['chrony']                    = true
default['redborder']['services']['clamav']                    = false
default['redborder']['services']['clamav-freshclam']          = false
default['redborder']['services']['druid-broker']              = false
default['redborder']['services']['druid-coordinator']         = false
default['redborder']['services']['druid-historical']          = false
default['redborder']['services']['druid-middlemanager']       = false
default['redborder']['services']['druid-overlord']            = false
default['redborder']['services']['druid-indexer']             = false
default['redborder']['services']['druid-router']              = false
default['redborder']['services']['rb-druid-indexer']          = false
default['redborder']['services']['http2k']                    = false
default['redborder']['services']['kafka']                     = false
default['redborder']['services']['keepalived']                = false
default['redborder']['services']['memcached']                 = true
default['redborder']['services']['n2klocd']                   = false
default['redborder']['services']['redborder-netflow2kafka']   = false
default['redborder']['services']['nginx']                     = false
default['redborder']['services']['postfix']                   = true
default['redborder']['services']['postgresql']                = false
default['redborder']['services']['radiusd']                   = false
default['redborder']['services']['rb-aioutliers']             = false
default['redborder']['services']['rb-arubacentral']           = false
default['redborder']['services']['rb-logstatter']             = false
default['redborder']['services']['rb-workers']                = false
default['redborder']['services']['redborder-agents']          = false
default['redborder']['services']['redborder-ale']             = false
default['redborder']['services']['redborder-cep']             = false
default['redborder']['services']['redborder-vortex']          = false
default['redborder']['services']['redborder-mem2incident']    = false
default['redborder']['services']['redborder-monitor']         = true
default['redborder']['services']['redborder-nmsp']            = false
default['redborder']['services']['rsyslog']                   = true
default['redborder']['services']['s3']                        = false
default['redborder']['services']['redborder-sflow2kafka']     = false
default['redborder']['services']['redborder-syslog2kafka']    = false
default['redborder']['services']['serf']                      = true
default['redborder']['services']['snmp']                      = true
default['redborder']['services']['snmptrap']                  = true
default['redborder']['services']['webui']                     = false
default['redborder']['services']['zookeeper']                 = false
default['redborder']['services']['firewall']                  = true
default['redborder']['services']['secor']                     = false
default['redborder']['services']['secor-vault']               = false
default['redborder']['services']['redis']                     = false
default['redborder']['services']['rb-reputation']             = false
default['redborder']['services']['redborder-hub']             = true
default['redborder']['services']['redborder-alarm-engine']    = true
default['redborder']['services']['ftp']                       = false
default['redborder']['services']['redborder-license']         = true
default['redborder']['services']['grr-fleetspeak']            = false
default['redborder']['services']['grr-adminui']               = false
default['redborder']['services']['grr-frontend']              = false
default['redborder']['services']['grr-worker']                = false

default['redborder']['systemdservices']['airflow-scheduler']        = ['airflow-scheduler']
default['redborder']['systemdservices']['airflow-webserver']        = ['airflow-webserver']
default['redborder']['systemdservices']['airflow-dag-processor']    = ['airflow-dag-processor']
default['redborder']['systemdservices']['airflow-triggerer']        = ['airflow-triggerer']
default['redborder']['systemdservices']['aerospike']                = ['aerospike']
default['redborder']['systemdservices']['cape-rooter']              = ['cape-rooter']
default['redborder']['systemdservices']['cape-processor']           = ['cape-processor']
default['redborder']['systemdservices']['cape']                     = ['cape']
default['redborder']['systemdservices']['cape-web']                 = ['cape-web']
default['redborder']['systemdservices']['drill']                    = ['drill']
default['redborder']['systemdservices']['chef-client']              = ['chef-client']
default['redborder']['systemdservices']['chef-server']              = ['opscode-erchef']
default['redborder']['systemdservices']['chrony']                   = ['chronyd']
default['redborder']['systemdservices']['clamav']                   = ['clamd@scan']
default['redborder']['systemdservices']['clamav-freshclam']         = ['clamav-freshclam']
default['redborder']['systemdservices']['druid-broker']             = ['druid-broker']
default['redborder']['systemdservices']['druid-coordinator']        = ['druid-coordinator']
default['redborder']['systemdservices']['druid-middlemanager']      = ['druid-middlemanager']
default['redborder']['systemdservices']['druid-historical']         = ['druid-historical']
default['redborder']['systemdservices']['druid-overlord']           = ['druid-overlord']
default['redborder']['systemdservices']['druid-indexer']            = ['druid-indexer']
default['redborder']['systemdservices']['druid-router']             = ['druid-router']
default['redborder']['systemdservices']['rb-druid-indexer']         = ['rb-druid-indexer']
default['redborder']['systemdservices']['ftp']                      = ['vsftpd']
default['redborder']['systemdservices']['http2k']                   = ['http2k']
default['redborder']['systemdservices']['kafka']                    = ['kafka']
default['redborder']['systemdservices']['keepalived']               = ['keepalived']
default['redborder']['systemdservices']['memcached']                = ['memcached']
default['redborder']['systemdservices']['n2klocd']                  = ['n2klocd']
default['redborder']['systemdservices']['redborder-netflow2kafka']  = ['redborder-netflow2kafka']
default['redborder']['systemdservices']['nginx']                    = ['nginx']
default['redborder']['systemdservices']['postfix']                  = ['postfix']
default['redborder']['systemdservices']['postgresql']               = ['postgresql']
default['redborder']['systemdservices']['radiusd']                  = ['radiusd']
default['redborder']['systemdservices']['rb-aioutliers']            = ['rb-aioutliers']
default['redborder']['systemdservices']['rb-arubacentral']          = ['rb-arubacentral']
default['redborder']['systemdservices']['rb-logstatter']            = ['rb-logstatter']
default['redborder']['systemdservices']['rb-workers']               = ['rb-workers']
default['redborder']['systemdservices']['redborder-agents']         = ['redborder-agents']
default['redborder']['systemdservices']['redborder-ale']            = ['redborder-ale']
default['redborder']['systemdservices']['redborder-cep']            = ['redborder-cep']
default['redborder']['systemdservices']['redborder-mem2incident']   = ['redborder-mem2incident']
default['redborder']['systemdservices']['redborder-monitor']        = ['redborder-monitor']
default['redborder']['systemdservices']['redborder-nmsp']           = ['redborder-nmsp']
default['redborder']['systemdservices']['rsyslog']                  = ['rsyslog']
default['redborder']['systemdservices']['s3']                       = %w(seaweedfs-filer seaweedfs-volume seaweedfs-master)
default['redborder']['systemdservices']['redborder-sflow2kafka']    = ['redborder-sflow2kafka']
default['redborder']['systemdservices']['redborder-syslog2kafka']   = ['redborder-syslog2kafka']
default['redborder']['systemdservices']['redborder-vortex']         = ['redborder-vortex']
default['redborder']['systemdservices']['snmp']                     = ['snmpd']
default['redborder']['systemdservices']['snmptrap']                 = ['snmptrapd']
default['redborder']['systemdservices']['webui']                    = ['webui']
default['redborder']['systemdservices']['zookeeper']                = ['zookeeper']
default['redborder']['systemdservices']['firewall']                 = ['firewalld']
default['redborder']['systemdservices']['secor']                    = ['rb-secor']
default['redborder']['systemdservices']['secor-vault']              = ['rb-secor-vault']
default['redborder']['systemdservices']['serf']                     = ['serf']
default['redborder']['systemdservices']['redis']                    = ['redis']
default['redborder']['systemdservices']['rb-reputation']            = ['redborder-reputation']
default['redborder']['systemdservices']['redborder-hub']            = ['redborder-hub']
default['redborder']['systemdservices']['redborder-alarm-engine']   = ['redborder-alarm-engine']
default['redborder']['systemdservices']['ftp']                      = ['vsftpd']
default['redborder']['systemdservices']['redborder-license']        = ['redborder-license']
default['redborder']['systemdservices']['grr-fleetspeak']           = ['grr-fleetspeak']
default['redborder']['systemdservices']['grr-adminui']              = ['grr-adminui']
default['redborder']['systemdservices']['grr-frontend']             = ['grr-frontend']
default['redborder']['systemdservices']['grr-worker']               = ['grr-worker']

# Balanced services
default['redborder']['manager']['balanced'] = [
  { port: 443, protocol: 'tcp', name: 'redborder nginx', service: 'nginx', redirected_service: 'nginx', persistence_timeout: 9600 },
  { port: 2055, protocol: 'udp', name: 'netflow/ipfix daemon', service: 'redborder-netflow2kafka', redirected_service: 'redborder-netflow2kafka', persistence_timeout: 30, health_port: 7983 },
  { port: 6343, protocol: 'udp', name: 'sflow daemon', service: 'redborder-sflow2kafka', redirected_service: 'redborder-sflow2kafka', persistence_timeout: 30, health_port: 7984 },
  { port: 514, protocol: 'udp', name: 'syslog daemon', service: 'redborder-syslog2kafka', redirected_service: 'redborder-syslog2kafka', persistence_timeout: 30, health_port: 7985 },
  { port: 514, protocol: 'tcp', name: 'syslog daemon', service: 'redborder-syslog2kafka', redirected_service: 'redborder-syslog2kafka', persistence_timeout: 30 },
  { port: 9092, protocol: 'tcp', name: 'kafka', service: 'kafka', redirected_service: 'kafka', persistence_timeout: 30 },
]

# Tier
default['redborder']['druid']['historical']['tier'] = 'default'
default['redborder']['druid']['historical']['maxsize'] = -1

# Virtual Ips
default['redborder']['manager']['virtual_ips'] = {
  internal: [{ service: 'postgresql' }],
  external: [
    { service: 'nginx' },
    { service: 'redborder-netflow2kafka' },
    { service: 'redborder-sflow2kafka' },
    { service: 'redborder-syslog2kafka' },
    { service: 'kafka' },
  ],
}

default['redborder']['pending_changes'] = 0

# Priority Filter
default['redborder']['intrusion_incidents_priority_filter'] = 'high'
default['redborder']['vault_incidents_priority_filter'] = 'error'

# Save Secor S3 raw path
default['redborder']['manager']['s3rawpath'] = 'rbraw'

# rb-reputation settings
default['redborder']['manager']['rb-reputation'] = {}
default['redborder']['manager']['rb-reputation']['workers'] = 300

# Policy Enforced
default['redborder']['manager']['policy_enforced'] = {}
default['redborder']['manager']['policy_enforced']['production'] = {}
default['redborder']['manager']['policy_enforced']['production']['host'] = ''
default['redborder']['manager']['policy_enforced']['production']['port'] = '8080'
default['redborder']['manager']['policy_enforced']['production']['actions'] = {}
default['redborder']['manager']['policy_enforced']['production']['actions']['delete_computer'] = {}
default['redborder']['manager']['policy_enforced']['production']['actions']['delete_computer']['url'] = '/wm/acl/rules/json'
default['redborder']['manager']['policy_enforced']['production']['actions']['delete_computer']['verb'] = 'Delete'
default['redborder']['manager']['policy_enforced']['production']['actions']['delete_all'] = {}
default['redborder']['manager']['policy_enforced']['production']['actions']['delete_all']['url'] = '/wm/acl/clear/json'
default['redborder']['manager']['policy_enforced']['production']['actions']['delete_all']['verb'] = 'Get'
default['redborder']['manager']['policy_enforced']['production']['actions']['list_computers'] = {}
default['redborder']['manager']['policy_enforced']['production']['actions']['list_computers']['url'] = '/wm/acl/rules/json'
default['redborder']['manager']['policy_enforced']['production']['actions']['list_computers']['verb'] = 'Get'

default['redborder']['manager']['policy_enforced']['development'] = {}
default['redborder']['manager']['policy_enforced']['development']['host'] = ''
default['redborder']['manager']['policy_enforced']['development']['port'] = '8080'
default['redborder']['manager']['policy_enforced']['development']['actions'] = {}
default['redborder']['manager']['policy_enforced']['development']['actions']['delete_computer'] = {}
default['redborder']['manager']['policy_enforced']['development']['actions']['delete_computer']['url'] = '/wm/acl/rules/json'
default['redborder']['manager']['policy_enforced']['development']['actions']['delete_computer']['verb'] = 'Delete'
default['redborder']['manager']['policy_enforced']['development']['actions']['delete_all'] = {}
default['redborder']['manager']['policy_enforced']['development']['actions']['delete_all']['url'] = '/wm/acl/clear/json'
default['redborder']['manager']['policy_enforced']['development']['actions']['delete_all']['verb'] = 'Get'
default['redborder']['manager']['policy_enforced']['development']['actions']['list_computers'] = {}
default['redborder']['manager']['policy_enforced']['development']['actions']['list_computers']['url'] = '/wm/acl/rules/json'
default['redborder']['manager']['policy_enforced']['development']['actions']['list_computers']['verb'] = 'Get'

# Default malware loaders and scores
default['redborder']['manager']['loaders']                                    = {}
default['redborder']['manager']['loaders']['virustotal_api_key']              = ''
default['redborder']['manager']['loaders']['fuzzy']                           = {}
default['redborder']['manager']['loaders']['fuzzy']['ssdeep_oldhashes_limit']     = 1000
default['redborder']['manager']['loaders']['fuzzy']['ssdeep_malwarehashes_limit'] = 1000

default['redborder']['manager']['malware'] = {}
default['redborder']['manager']['malware']['threshold'] = 50
default['redborder']['manager']['malware']['incidents_priority'] = 'critical'
# Incidents of the mails quarantined by the mail gateways (webui: malware settings, Mail Gateway)
default['redborder']['manager']['malware']['mail_incidents'] = false
default['redborder']['manager']['malware']['mail_incidents_priority'] = 'high'

default['redborder']['manager']['loaders']['scores']                          = {}
default['redborder']['manager']['loaders']['scores']['hash']                  = {}
default['redborder']['manager']['loaders']['scores']['hash']['g_rt_score']    = 1
default['redborder']['manager']['loaders']['scores']['hash']['g_fb_score']    = 0
default['redborder']['manager']['loaders']['scores']['hash']['g_sb_score']    = 0
default['redborder']['manager']['loaders']['scores']['hash']['rt_virustotal'] = 0.5
default['redborder']['manager']['loaders']['scores']['hash']['rt_metascan']   = 0.5
# default['redborder']['manager']['loaders']['scores']['hash']['rt_brightcloud'] = 0
default['redborder']['manager']['loaders']['scores']['hash']['fb_virustotal'] = 0.4
default['redborder']['manager']['loaders']['scores']['hash']['fb_metascan']   = 0.25
default['redborder']['manager']['loaders']['scores']['hash']['fb_clamscan']   = 0.25
# default['redborder']['manager']['loaders']['scores']['hash']['fb_decompress'] = 0
default['redborder']['manager']['loaders']['scores']['hash']['fb_yara']       = 0.1
# default['redborder']['manager']['loaders']['scores']['hash']['fb_kaspersky']  = 0
default['redborder']['manager']['loaders']['scores']['hash']['sb_fuzzy']      = 0.5
default['redborder']['manager']['loaders']['scores']['hash']['sb_cuckoo']     = 0.5

default['redborder']['manager']['loaders']['scores']['ip'] = {}
default['redborder']['manager']['loaders']['scores']['ip']['g_rt_score']    = 1
default['redborder']['manager']['loaders']['scores']['ip']['g_fb_score']    = 0
default['redborder']['manager']['loaders']['scores']['ip']['g_sb_score']    = 0
default['redborder']['manager']['loaders']['scores']['ip']['rt_otx']        = 0.5
default['redborder']['manager']['loaders']['scores']['ip']['rt_metascan']   = 0.5
# default['redborder']['manager']['loaders']['scores']['ip']['rt_brightcloud'] = 0

default['redborder']['manager']['loaders']['scores']['url'] = {}
default['redborder']['manager']['loaders']['scores']['url']['g_rt_score']      = 1
default['redborder']['manager']['loaders']['scores']['url']['g_fb_score']      = 0
default['redborder']['manager']['loaders']['scores']['url']['g_sb_score']      = 0
# default['redborder']['manager']['loaders']['scores']['url']['rt_brightcloud']  = 0
default['redborder']['manager']['loaders']['scores']['url']['rt_metascan']     = 0.5
default['redborder']['manager']['loaders']['scores']['url']['rt_virustotal']   = 0.5
