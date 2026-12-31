cookbook-rb-manager CHANGELOG
===============

## 13.12.4

  - Miguel Negrón
    - [0a6a681] Merge pull request #518 from redBorder/bugfix/#28098_s3cfg_permissions
  - manegron
    - [c487066] Make /root/.s3cfg_initial readable only by root

## 13.12.3

  - Miguel Negrón
    - [6039374] Merge pull request #517 from redBorder/improvement/#28026_cookbook_sbom_deps
  - manegron
    - [60b15c9] Add the cookbook dependencies and the installed packages to the SBOM

## 13.12.2

  - Miguel Negrón
    - [98b56c4] Merge pull request #516 from redBorder/improvement/#28023_actions_node24
  - manegron
    - [e2e1df2] Update the pinned actions to their Node 24 versions

## 13.12.1

  - Miguel Negrón
    - [e0ac463] Merge pull request #512 from redBorder/improvement/#27985_pin_ci_tools
  - manegron
    - [6b74e5b] Pin the CI tools and restrict the workflow token

## 13.12.0

  - Miguel Negrón
    - [be2205e] Merge pull request #511 from redBorder/improvement/#27955_sudoers_monitor
  - manegron
    - [f1aa1a3] Remove the sudoers entries of redborder-monitor

## 13.11.0

  - Miguel Negrón
    - [466a686] Merge pull request #510 from redBorder/improvement/#27940_monitor_status_tcp
  - manegron
    - [3b698a5] Answer the status of redborder-monitor on the sync network

## 13.10.3

  - Miguel Negrón
    - [6c905e3] Merge pull request #509 from redBorder/improvement/#27921_optional_data_bag_items
  - manegron
    - [6c905e3] Read the optional data bag items without logging an error when they do not exist

## 13.10.2

  - Miguel Negrón
    - [01e2fab] Merge pull request #508 from redBorder/bugfix/#27912_reputation_empty_sensor_uuid
  - manegron
    - [01e2fab] Skip the mail gateways without sensor uuid in the rb-reputation allowlist

## 13.10.1

  - Miguel Negrón
    - [fc7e667] Merge pull request #507 from redBorder/bugfix/#27893_reputation_known_gateways
  - manegron
    - [fc7e667] Pass the sensor_uuid of the mail gateways to the nginx of rb-reputation

## 13.10.0

  - Miguel Negrón
    - [4fb539a] Merge pull request #506 from redBorder/improvement/#27872_read_roles_with_search
  - manegron
    - [eacb270] Read the Chef roles once per run with a search

## 13.9.2

  - Miguel Negrón
    - [cf1ca42] Merge pull request #485 from redBorder/bugfix/#27255_avoid_forcing_crb
  - Felix Lopez Da Silva
    - [8cf7744] Remove enable crb

## 13.9.1

  - Miguel Negrón
    - [64c5ed2] Merge pull request #505 from redBorder/feature/sbom
  - manegron
    - [64c5ed2] Generate the SBOM and the vulnerability report of each release

## 13.9.0

  - Miguel Negrón
    - [465e3d3] Merge pull request #504 from redBorder/feature/cep_detections
  - manegron
    - [c66e6be] Run the cep pipeline and index rb_cep when redborder-cep runs in the cluster

## 13.8.1

  - Miguel Negrón
    - [defed41] Merge pull request #503 from redBorder/bugfix/redborder_reputation_service

## 13.8.0

  - Miguel Negrón
    - [50e13e7] Merge pull request #502 from redBorder/feature/threat_intelligence_detections

## 13.7.0

  - Miguel Negrón
    - [8c56200] Merge pull request #501 from redBorder/feature/mail_quarantine_incidents

## 13.6.0

  - Miguel Negrón
    - [73fdeb6] Merge pull request #500 from redBorder/improvement/zookeeper_one_new_member

## 13.5.1

  - Miguel Negrón
    - [f835cdf] Merge pull request #499 from redBorder/improvement/create_aerospike_indexes

## 13.5.0

  - Miguel Negrón
    - [cfd9719] Merge pull request #498 from redBorder/bugfix/webui_group_chef_keys
    - [1644dba] Merge pull request #497 from redBorder/feature/mail_gateway
  - manegron
    - [cfd9719] Merge pull request #498 from redBorder/bugfix/webui_group_chef_keys
    - [1644dba] Merge pull request #497 from redBorder/feature/mail_gateway
    - [9098152] Create the webui group before restricting the chef keys
    - [3584527] Configure the managers for the mail gateways

## 13.4.2

  - Miguel Negrón
    - [f5b65ba] Merge pull request #496 from redBorder/bugfix/chef_keys_permissions
  - manegron
    - [f5b65ba] Merge pull request #496 from redBorder/bugfix/chef_keys_permissions
    - [49c4cce] Restrict the permissions of the chef keys and the data bag secret

## 13.4.1

  - Miguel Negrón
    - [99d013f] Merge pull request #495 from redBorder/bugfix/optional_data_bag_item_decrypt
    - [a48d052] Merge pull request #494 from redBorder/improvement/optional_data_bag_items
  - manegron
    - [99d013f] Merge pull request #495 from redBorder/bugfix/optional_data_bag_item_decrypt
    - [7e82695] Decrypt optional data bag items inside optional_data_bag_item
    - [a48d052] Merge pull request #494 from redBorder/improvement/optional_data_bag_items
    - [6c72449] Load optional data bag items without misleading errors

## 13.4.0

  - Miguel Negrón
    - [7ee697e] Merge pull request #493 from redBorder/improvement/webui_managers_yml
  - manegron
    - [7ee697e] Merge pull request #493 from redBorder/improvement/webui_managers_yml
    - [a95b9ac] Pass the managers of the cluster to the webui configuration

## 13.3.0

  - Miguel Negrón
    - [7e5c785] Merge pull request #492 from redBorder/improvement/#27592_cluster_members
  - manegron
    - [7e5c785] Merge pull request #492 from redBorder/improvement/#27592_cluster_members
    - [3fc608b] Keep the keepalived configuration when the topology is degraded
    - [efd83df] Move the begin/rescue blocks of cluster members to methods (cookstyle)
    - [a7f1b06] Replace the /etc/hosts line of a manager when its sync address changes
    - [a9fa950] Pass the sync addresses of the retired members to seaweedfs
    - [779e0d8] Keep cluster membership in the cluster_members data bag

## 13.2.0

  - Juan Soto
    - [1547da7] Configure redborder-syslog2kafka and keep rsyslog local when it is enabled
    - [e11a728] Add redborder-syslog2kafka service, virtual ip and UDP/TCP 514 balancing

## 13.1.0

  - Miguel Negrón
    - [58f5ceb] Merge pull request #490 from redBorder/bugfix/cgroup_try_restart_missing_unit
  - manegron
    - [58f5ceb] Merge pull request #490 from redBorder/bugfix/cgroup_try_restart_missing_unit
    - [2c2d2b4] Explain chef-server in the services groups
    - [b51964e] Disable chef-server in the chef-server secondaries instead of checking the erchef unit
    - [e48fbae] No chef-server memory without erchef and no own s3.service without the nginx s3 vhost

## 13.0.0

  - Miguel Negrón
    - [a443c94] Merge pull request #482 from redBorder/improvement/#27292_remove_consul
  - manegron
    - [a443c94] Merge pull request #482 from redBorder/improvement/#27292_remove_consul
    - [7116bcb] Merge branch 'development' into improvement/#27292_remove_consul
    - [2923107] Merge branch 'development' into improvement/#27292_remove_consul
    - [9b68de3] Merge with development
    - [3d403bd] Merge with development
    - [e23ac1c] Create backups of hosts file before update
    - [b937019] Only add to etc/hosts service that are active
    - [110ac8f] Remove consul dependencies

## 12.6.0

  - manegron
    - [7be09c0] Pass engine_group to rbscanner config

## 12.5.0

  - Juan Soto
    - [28b72a6] Improvement #27278: http2k rejects unknown sensor UUIDs and unauthorized topics (#488)

## 12.4.0

  - Miguel Negrón
    - [d047315] Merge pull request #487 from redBorder/improvement/#27550_add_redborder_logo_to_motd
  - manegron
    - [d047315] Merge pull request #487 from redBorder/improvement/#27550_add_redborder_logo_to_motd
    - [3d20c5d] Add redborder logo and docs link to motd and show only failed/unknown services

## 12.3.0



## 12.2.0

  - Miguel Negrón
    - [568baaf] Merge pull request #484 from redBorder/rework_scanner_module
  - manegron
    - [568baaf] Merge pull request #484 from redBorder/rework_scanner_module
    - [6b322b5] New scanner

## 12.1.0

  - nilsver
    - [d9430ee] remove dead sflow pipeline
    - [563c66d] Pass the SeaweedFS S3 port to redborder-vortex
    - [230808c] Keep the memory weight of logstash (80) for redborder-vortex
  - José Jiménez
    - [d98ca26] Replace logstash with redborder-vortex

## 12.0.0

  - Miguel Negrón
    - [19a79ea] Merge pull request #478 from redBorder/improvement/#27293_minio_to_seaweed
  - manegron
    - [19a79ea] Merge pull request #478 from redBorder/improvement/#27293_minio_to_seaweed
    - [05b2e4f] Swap minio by seaweed

## 11.1.0

  - Miguel Negrón
    - [74ea143] Merge pull request #481 from redBorder/improvement/#27281_redborder_nmsp
  - manegron
    - [74ea143] Merge pull request #481 from redBorder/improvement/#27281_redborder_nmsp
    - [693d163] Pass to rb-nmsp only sensor it needs

## 11.0.0

  - Miguel Negrón
    - [26a087c] Merge pull request #477 from redBorder/improvement/#27292_migrate_to_cinc
  - manegron
    - [26a087c] Merge pull request #477 from redBorder/improvement/#27292_migrate_to_cinc
    - [90a292f] Fix get_virtual_ip_info crash on managers without services
    - [2dd1c14] Migrate to cinc
  - aguzman
    - [8a4793b] Bump version
    - [362b46d] Merge pull request #468 from redBorder/bugfix/#27177_rb_clean_segments
  - rb-aguzman
    - [362b46d] Merge pull request #468 from redBorder/bugfix/#27177_rb_clean_segments
  - ljblancoredborder
    - [8591090] clean minio even if this node has not druid running

## 10.1.1

  - ljblancoredborder
    - [362b46d] Merge pull request #468 from redBorder/bugfix/#27177_rb_clean_segments
    - [8591090] clean minio even if this node has not druid running

## 10.1.0

  - Miguel Negrón
    - [0ee29ff] Merge pull request #473 from redBorder/improvement/#157_do_not_use_a_standard_auth_token
  - manegron
    - [0ee29ff] Merge pull request #473 from redBorder/improvement/#157_do_not_use_a_standard_auth_token
    - [fec7202] Merge branch 'development' into improvement/#157_do_not_use_a_standard_auth_token
  - Juan Soto
    - [56899c8] Merge branch 'master' into improvement/#157_do_not_use_a_standard_auth_token
    - [aa08364] Read the hub registration token from the rBglobal data bag
    - [4e6994a] Pass the hub auth and registration tokens from the passwords data bag to rbhub_config

## 10.0.0

  - Miguel Negrón
    - [18386b9] Merge pull request #464 from redBorder/improvement/#27039_split_brain_remediation
  - manegron
    - [18386b9] Merge pull request #464 from redBorder/improvement/#27039_split_brain_remediation
    - [35a4331] Merge branch 'development' into improvement/#27039_split_brain_remediation
  - David Vanhoucke
    - [0040cbf] fix lint
    - [8ca4cc0] introduce unicast for postgresql

## 9.1.0

  - rb-aguzman
    - [fde7e1a] Merge pull request #474 from redBorder/improvement/#27227_add_grr_to_s3
  - vimesa
    - [579ca34] Send S3 variables to the GRR configuration

## 9.0.0

  - Miguel Negrón
    - [ec7f059] Merge pull request #472 from redBorder/add_netflow2kafka_sflow2kafka_and_remove_f2k_and_sfacctd
  - manegron
    - [ec7f059] Merge pull request #472 from redBorder/add_netflow2kafka_sflow2kafka_and_remove_f2k_and_sfacctd
    - [3ac3b83] Adapt attributes
    - [ee3d499] Rename sflow2kafka and netflow2kafka to redborder-sflow2kafka and redborder-netflow2kafka
    - [f71e514] Add sflow2kafka and netflow2kafka
  - Felix Lopez Da Silva
    - [da87757] Release 8.3.1
  - Vimesa
    - [de2c326] Feature/#26699 config grr ssl (#465)

## 8.3.1

  - Vimesa
    - [de2c326] Feature/#26699 config grr ssl (#465)

## 8.3.0

  - nilsver
    - [54843cc] remove require
    - [7140611] Remove logstash split traffic setting
    - [4609911] Require cookbook-rb-flow-agent
    - [df81360] Depend on rb-flow-agent cookbook

## 8.2.2

  - José Jiménez
    - [1f472c7] Add ips sensor condition to push trap pipeline

## 8.2.1

  - Juan Soto
    - [fc1932e] Replace rescue modifier with begin/rescue and warn when rb_init_conf.yml can't be read
  - manegron
    - [6f16488] FIx getting ipaddress_sync by loading rb_init_conf.yml

## 8.2.0

  - Pablo Pérez
    - [71d6837] add serf as service

## 8.1.0

  - Miguel Negrón
    - [e7c1254] Merge pull request #458 from redBorder/improvement/#26867_reduce_chef_server_queries
  - manegron
    - [e7c1254] Merge pull request #458 from redBorder/improvement/#26867_reduce_chef_server_queries
    - [eb9db69] Reduce chef server queries

## 8.0.4

  - Miguel Negrón
    - [0b16c50] Merge pull request #457 from redBorder/improvement/#26794_disable_clamd_by_defaul
  - manegron
    - [0b16c50] Merge pull request #457 from redBorder/improvement/#26794_disable_clamd_by_defaul
    - [bd6e258] Disable clamav by default

## 8.0.3

  - manegron
    - [c413c91] Upload cookbook only if opscode-erchef is active

## 8.0.2

  - manegron
    - [31b19ca] Remove duplicated call to get_cluster_sensors_info

## 8.0.1


  - manegron
    - [066be2c] Build memcached_hosts with IP instead of host.node

## 8.0.0

  - Miguel Negrón
    - [ebe72e0] Merge pull request #446 from redBorder/feature/#26031_implement_snapshot_configuration_rollback
  - manegron
    - [ebe72e0] Merge pull request #446 from redBorder/feature/#26031_implement_snapshot_configuration_rollback
    - [caf130e] add ftp to full mode
    - [9614a09] Update with development
  - Juan Soto
    - [78ed913] Merge remote-tracking branch 'origin/master' into feature/#26031_implement_snapshot_configuration_rollback
    - [8431d63] Drop the now-unused passwords/ftp data-bag read
    - [930d5b5] Add ftp -> vsftpd to systemdservices, used by rbcli's service commands
    - [917cb85] Call rb_selinux_config's FTP labeling after vsftpd_config creates the directory
    - [fec0c24] Pass ftp_enabled to rb_selinux_config for vsftpd SELinux labeling
    - [06a337b] Merge remote updates (development sync) into feature branch
    - [4f52a4e] Update rb_backup_transfer_config call site for the cookbook-vsftpd rename
    - [7ecc57b] Drop manual FTP firewall port gating, now handled in cookbook-rb-firewall
    - [5d44a96] Fix cookstyle Layout/MultilineOperationIndentation offense
    - [ebd1f9f] Revert "Add Veeam Backups sensor to monitor collection"
    - [3358b8a] Revert "Add rb_veeam_backup_jobs to the Druid indexer task list"
    - [7691176] Revert "Build source tarball via tar instead of git archive"
    - [3dadc09] Merge development into feature/#26031_implement_snapshot_configuration_rollback
    - [e7943da] Remove TFTP backup-transfer wiring, FTP only
    - [ea5efe7] Only open FTP/TFTP firewall ports while the service is enabled
    - [944d4a5] Pass ftp_accounts map instead of a single ftp_password
    - [b36bdad] Honor redborder.manager.services.overwrite in manager_services()
    - [aa1a4d0] Build source tarball via tar instead of git archive
    - [bb6745f] Wire in cookbook-rb-backup-transfer for FTP/TFTP config backup
    - [9ade3a6] Merge branch 'development' of github.com:redBorder/cookbook-rb-manager into feature/#26031_implement_snapshot_configuration_rollback
    - [03da09d] Add rb_veeam_backup_jobs to the Druid indexer task list
    - [8fc1bce] Merge branch 'master' of github.com:redBorder/cookbook-rb-manager into feature/#veeam_integration
    - [e38e5f7] Add Veeam Backups sensor to monitor collection

## 7.0.0

  - José Jiménez
    - [d54ed0f] add trap task

## 6.0.1

  - Nils
    - [ceaa497] fix bug if redborder-hub was down on 1 node

## 6.0.0

  - Miguel Negrón
    - [1e2620e] Merge pull request #449 from redBorder/improvement/#26241_add_redborder_license
  - manegron
    - [1e2620e] Merge pull request #449 from redBorder/improvement/#26241_add_redborder_license
    - [e3b20d8] Clean comments
  - vimesa
    - [e8d2808] Fix test
    - [f52d912] Merge with development
    - [f1fdc34] Add a new method for monitor sensors
    - [58ab0fa] Restore to original state
    - [e0d7d1f] Add the two missing intrusion sensors
    - [871c90e] Add redborder-license config

## 5.30.0

  - Vimesa
    - [923b9bd] Feature/#26201 Installation and Configuration of GRR

## 5.29.0

  - vimesa
    - [6f28867] Add redborder-hub settings

## 5.28.1

  - Nils
    - [c65c263] add logstash to cgroup

## 5.28.0

  - David Vanhoucke
    - [8eb3050] add redborder-alarm-engine

## 5.27.3

  - Vimesa
    - [8ae5dc4] Add a new script to authorize the user redborder-monitor (#432)

## 5.27.2

  - Pablo Pérez
    - [e28024d] Bugfix/#24059 download file and historical not working (#434)

## 5.27.1

  - nilsver
    - [18e2b18] #25559 add vm and exsi nodes (#430)

## 5.27.0

  - Pablo Pérez
    - [57d4521] Feature #23745 Extend monitor Capabilities to support services monitoring (#428)
  - ptorresred
    - [bc479f1] Feature/#22343 integrate cape (#381)

## 5.26.0

  - Jose Jimenez
    - [0e5d3a7] Add snmptrapd service

## 5.25.0

  - ptorresred
    - [bc479f1] Feature/#22343 integrate cape (#381)

## 5.24.11

  - ljblancoredborder
    - [c1f0c13] Keep monitor pipeline always running to read in post; to stop reading in input topic
    - [f95e1d1] no namespace feed is always rb_monitor_post

## 5.24.10

  - manegron
    - [a52a313] Add rescue

## 5.24.9

  - manegron
    - [50e6c3d] Bump version

## 5.24.8

  - manegron
    - [c7363d5] Fix typo in get namespace script

## 5.24.7

  - manegron
    - [a418a9a] Edit log message

## 5.24.6

  - manegron
    - [b485855] fix lint

## 5.24.5

  - manegron
    - [3586b2b] Add rescue to namespaces and org

## 5.24.4

  - manegron
    - [6b61476] Hot fix get_orgs
    - [62b6fbe] Add rescue in load role (#417)
    - [6875f0f] Add snmp, redfish and ipmi sensors (#413)
  - david vhk
    - [d74fa4d] Merge branch 'master' into development
  - David Vanhoucke
    - [973da2c] bump version
    - [3aed548] bump version
  - Miguel Negrón
    - [62b6fbe] Add rescue in load role (#417)
    - [6875f0f] Add snmp, redfish and ipmi sensors (#413)

## 5.24.3

  - Miguel Negrón
    - [62b6fbe] Add rescue in load role (#417)

## 5.24.2

  - Miguel Negron
    - [6875f0f] Add snmp, redfish and ipmi sensors (#413)

## 5.24.1

  - nilsver
    - [1e5bd77] Find a correct way to limit access to password data bags from sensors

## 5.24.0

  - Rafael Gomez
    - [be00d3c] Change execution order of yara after logstash cookbook
  - Pablo Pérez
    - [075331f] Add ips pipeline if ips
    - [f1e8144] Add reputation_managers to logstash
    - [3c8dec1] Change high to critical
    - [eb5a22b] Add malware_incidents_priority
    - [61e2c73] Pass malware score threshold as int
    - [f7aa496] Add malware threshold to logstash cookbook

## 5.23.1

  - vimesa
    - [18438e7] Add proxy_nodes to configure redborder-monitor

## 5.23.0

  - Juan Soto
    - [8d0efae] Feature/#23005 integrate drill service (#406)

## 5.22.0

  - Rafael Gomez
    - [605c042] Pass airflow_webserver_hosts to common airflow configuration
  - vimesa
    - [e350869] Add new variable logstash hosts
    - [523669e] Add airflow user in sudoers
    - [c57395d] Add variables for MinIo connection

## 5.21.4

  - Rafael Gomez
    - [ed7ab52] Change ssh data bag from rBglobal to passwords again

## 5.21.3

  - nilsver
    - [9e58178] add default.rb
    - [165705c] revert changes

## 5.21.2

  - vimesa
    - [fe888e9] Pass the new ipsync variable to logstash

## 5.21.1

  - Rafael Gomez
    - [88655d8] Include intrusion proxy mode to excluded_patterns
  - nilsver
    - [02bda35] move data bag ssh to rBglobal
    - [aaeb601] add ips in proxy mode

## 5.21.0

  - Rafa Gómez
    - [6959f74] Improvement/#23269 create malware recipe (#394)

## 5.20.0

  - Rafa Gómez
    - [28ccf77] Feature/#23213 Make dag processor and airflow triggerer cluster compatible (#391)

## 5.19.0

  - Rafa Gómez
    - [70e009d] Feature/#23083 Make airflow compatible with a cluster-node environment (#387)

## 5.18.0

  - Rafael Gomez
    - [8e46267] Fix linter and unify airflow cookbook configuration
    - [caab11d] Passing the management ip to airflow cookbook
  - vimesa
    - [4ef54ab] Modify memory of airflow
    - [1accb3c] Add airflow ports, modify airflow config
    - [4ce7cb1] Modify configuration of airflow
    - [fae866b] Add airflow secrets
    - [7fff9e9] Add airflow

## 5.17.3

  - nilsver
    - [1e5a1ab] remove dependency on serf

## 5.17.2

  - Pablo Pérez
    - [929693e] Add virustotal api key default value

## 5.17.1

  - manegron
    - [6957b42] Update configure.rb

## 5.17.0

  - manegron
    - [aba533b] Add rb-reputation

## 5.16.2

  - manegron
    - [d0020d0] Adapt s3_malware_secrets

## 5.16.1

  - Rafa Gómez
    - [ca25dd7] Bugfix/#22761 Aerospike should point to sync ip in webui (#374)

## 5.16.0

  - Pablo Pérez
    - [3e29e14] Increment aerospike memory
    - [565751c] add defatult malware loaders
    - [20dbb9d] Added cron task create_aerospike_secondary_indexes_daily
    - [7b93c26] Add policy enforced data into node

## 5.15.3

  - nilsver
    - [b8e643d] Bugfix/20613 sflow locations show double if same ip (#287)

## 5.15.2

  - Rafael Gomez
    - [34163b6] Change ipaddress variable to ipaddress_sync
  - manegron
    - [f462847] Fix aerospike

## 5.15.1

  - nilsver
    - [3184297] fix from other task iptables
  - ljblancoredborder
    - [6281f9d] adding nginx as a vip and as balanced service for clustering

## 5.15.0

  - nilsver
    - [9fc4722] catch empty hash value
    - [8ab67bf] move to firewall cookbook
    - [6b11037] remove resource passing to webui
    - [94b1322] fix logic
    - [1b930ec] pass action to webui
    - [4b8e1b4] pass virtual ip to remove action

## 5.14.0

  - Rafael Gomez
    - [6b9720e] Disable aerospike by default

## 5.13.1

  - Pablo Pérez
    - [b271dae] Update default.rb

## 5.13.0

  - Pablo Pérez
    - [2c3f65f] Pass s3_secrets to logstash cookbook
    - [762e5f2] Bring back malware pipeline

## 5.12.0

  - Pablo Torres
    - [5036140] Feature #22342: Add malware datasource

## 5.11.1

  - Pablo Pérez
    - [7c051b3] Feature/#22453 create s3 malware bucket (#343)

## 5.11.0

  - Rafael Gomez
    - [3178d63] Remove auth token
    - [f853baa] Passing auth token to redborder agents cookbook
    - [ac49456] Merge branch 'master' into feature/#22472_replace_title_description_generation_with_redborder_agents
    - [e0a89c0] Remove redborder-llm configuration and dependencies

## 5.10.0

  - Daniel Castro
    - [cf9c60b] aerospike seed fix
    - [e967a33] pass only aerospike and add safety dig
    - [9502585] add sync ip to cookbook parameters
    - [d5c8c0d] add cdomain and managers_per_service
    - [b3b93da] add aerospike to full services_group
    - [6370c83] include aerospike service

## 5.9.1

  - manegron
    - [396915c] Refactor code
  - nilsver
    - [913d0e5] clean up code
    - [20c9a5c] different handling for monitor
    - [3059041] split data indexed per namespace for rb_monitor

## 5.9.0

  - ljblancoredborder
    - [dd2784b] ignore gemfile.lock
  - Juan Soto #22210_scanner_module_to_enrich_and_create_assets
    - [594919b] Add missing rb_host_discovery task to indexer tasks

## 5.8.3

  - ptorresred
    - [6918c60] Feature #22517: Add yara cookbook (#345)

## 5.8.2

  - manegron
    - [fed0825] Merge pull request #340 from redBorder/feature/#20809_mcp
    - [2cc4c6f] Add ipaddress sync to rb-agents
    - [45acf6b] Rename google_gemini to gemini
    - [d2f6e41] Remove llm_service and model_name to model
    - [c45354e] Add redborder-agents service
    - [e8af8b0] Bump version
    - [00d575f] Remove mongodb (again)
    - [fed0825] Merge pull request #340 from redBorder/feature/#20809_mcp
    - [e8af8b0] Bump version
    - [00d575f] Remove mongodb (again)

## 5.8.1

  - Miguel
    - [00d575f] Remove mongodb (again)

## 5.8.0

  - Rafael Gomez
    - [33799e4] Passing cdomain to redis cookbook
    - [2f8fef9] Passing redis config to logstash and mem2incident
    - [b127e48] Comment redis var in mem2 and logstash
    - [3dcea26] Adding default redis sentinel port
    - [2c1f667] Adding redis coookbook and passing variables
  - jnavarrorb
    - [bab7ffb] Remove cookbook-cron from redborder_s cookbooks
    - [949388a] Remove executable permissions on non-executable file


## 5.7.0

  - nilsver
    - [ddebd77] replace mongodb

## 5.6.1

  - nilsver
    - [f6783ad] only query scanner sensors from managers

## 5.6.0

  - Pablo Torres
    - [e6961e6] Improvement #21846: remove custom dimensions

## 5.5.0

  - Rafael Gomez
    - [f184c0b] Passing postgresql_hosts to postgresql cookbook
    - [acb7328] Update memory service configurations and adjust virtual IP settings
    - [099d768] Add check for cluster installation before restarting webui service
    - [ae1c739] Remove 'redborder-postgresql' from core services group configuration
    - [564e6fc] Changing order of postgresql cookbook
    - [b1a8ffc] Passing virtual_ips variable to postgresql
    - [18c42c1] Adding internal virtual IPs
    - [837ce9c] Delete resources/libraries/open_kafka_port.rb

  - David Vanhoucke
    - [9c55ba7] change way to update etc hosts

## 5.4.9

  - Pablo Torres
    - [c54fdf4] Feature #21767: add druid metrics to pipeline

## 5.4.8

  - Rafael Gomez
    - [4810e5c] Refactor S3 secrets handling to convert data bag item to hash

## 5.4.7

  - Rafael Gomez
    - [0f67bf0] Add dimensions loading from YAML files in get_indexer_tasks method
    - [9b6f654] Refactor get_indexer_tasks method to remove unnecessary variable assignment
    - [cf81291] Add kafka brokers and namespaces initialization to get_indexer_tasks method
    - [505212a] Add druid indexer tasks calculation to prepare_system recipe
    - [6430ac6] Add get_indexer_tasks method to RbManager::Helpers module

## 5.4.6

  - Rafael Gomez
    - [1865b5a] Remove logrotate configuration for Logstash

## 5.4.5

  - Rafael Gomez
    - [2addeb0] Update Nginx and Minio configuration for S3 services

## 5.4.4

  - nilsver
    - [eb36dc5] reset last_makecache
    - [62fbf11] Add check for 24h

## 5.4.3

  - Juan Soto
    - [90ddf28] Send flow sensor to firewall cookbook

## 5.4.2

  - Pablo Pérez
    - [96fe794] add vault sensors into firewall configuration

## 5.4.1

  - Rafael Gomez
    - [405cef5] Add RSA key templates for SSH configuration

## 5.4.0

  - Miguel Negrón
    - [e2b38fc] Fix configure cdomain for s3cfg_initial file

## 5.3.2

  - Pablo Pérez
    - [c865f4d] Merge pull request #305 from redBorder/feature/#21708_remove_darklist
  - vimesa
    - [be023a4] Remove darklist
  - David Vanhoucke
    - [a6dd297] bump version
  - nilsver
    - [2986e63] Bugfix/20867 change erchef service to cdomain (#289)

## 5.3.1

  - nilsver
    - [2986e63] Bugfix/20867 change erchef service to cdomain (#289)

## 5.3.0

  - Rafael Gomez
    - [000215f] Add consul_server? method and integrate into configuration logic
    - [43ce16a] Add should_be_consul_server? method to determine server eligibility

## 5.2.0

  - Miguel Negrón
    - [ef809f8] Merge pull request #297 from redBorder/feature/#21232_refactor_license_system_ng
  - Rafael Gomez
    - [b8eaaf9] Add get_all_mobility_sensors_info method and integrate into system configuration
    - [5edc7ca] Add get_all_ips_sensors_info method and integrate into pipeline configuration

## 5.1.0

  - Miguel Alvarez
    - [a93b7a5] Add intrusion & intrusioncp sensors
    - [b512c3b] add intrusioncp to logstash pipelines
    - [64d856c] Add intrusioncp sensor type

## 5.0.3

  - Rafael Gomez
    - [91557b9] Improve error handling for external services in PostgreSQL and MinIO configurations

## 5.0.2

  - jnavarrorb
    - [a4fa7e3] Fix empty string

## 5.0.1

  - Miguel Negrón
    - [05cccc8] New memory distribution

## 5.0.0

  - Miguel Álvarez
    - [be3af6e] Add all zk servers and kafka brokers
    - [fdd3e3e] Update cluster info to include cpu cores and remove druid realtime
    - [4cc17f5] Notify delayed restart of druid indexer if change
    - [29d0a38] Fix order of druid indexer config to allow acc to node druid-indexer-tasks
    - [dd7ae0b] Add namespaces to druid-indexer
    - [c081a5f] Add indexer and router
    - [5180361] Restart druid indexer and router if common runtime updated
    - [3719436] Add rb-druid-indexer cookbook as dependency
    - [5afd48e] use rb_druid_indexer_config
    - [6747b9c] Configure druid indexer

## 4.10.3

  - Pablo Pérez
    - [443e1ca] refactor for no usage of node
    - [1c68a80] Done saving data in node
    - [88ce85f] Created the helper and added into web

## 4.10.2

  - nilsver
    - [f1c7741] add cdomain

## 4.10.1

  - nilsver
    - [0b1c65d] remove parent_id check

## 4.10.0

  - David Vanhoucke
    - [78d4d6c] activate logstash intrusion for intrusion sensor
  - Miguel Alvarez
    - [03b0ad5] Add rules for intrusion sensor

## 4.9.0

  - Pablo Pérez
    - [7733638] align elements
    - [3118dbb] rename redborder-ai to redborder-llm

## 4.8.3

  - nilsver
    - [be38558] ensure configuration

## 4.8.2

  - nilsver
    - [d1b76b6] disable logstatter if logstash not running

## 4.8.1

  - Rafael Gomez
    - [d56908f] Update core services group

## 4.8.0

  - Miguel Alvarez
    - [729685f] Add secor cookbook rb-secor

## 4.7.5

  - Miguel Alvarez
    - [c54973b] Use CPU num

## 4.7.4

  - nilsver
    - [78005ed] add more checks2

## 4.7.3

  - Miguel Negrón
    - [46efa0c] dont pass s3_hostname con configure_certs && add_aioutliers

## 4.7.2

  - David Vanhoucke
    - [2971573] load s3_host from s3_secrets databag

## 4.7.1

  - Miguel Negrón
    - [7a34132] Fix lint

## 4.7.0

  - Miguel Negrón
    - [bc1f5b4] Always enable vault pipeline for the alarms

## 4.6.4

  - Miguel Alvarez
    - [e461f49] Always create s3cfg_initial

## 4.6.3

  - Nils
    - Add cookbook for firewall

## 4.6.2

  - Juan Soto
    - [3b4542f] Change definition of vrrp_secrets

## 4.6.1

  - Rafa Gómez
    - [b873b58] skip child proxy sensors
  - jnavarrorb
    - [b450479] fix pipelines for flow if proxy has flow sensors

## 4.6.0

  - David Vanhoucke
    - [b4abc7a] execute add_mcli before installing and registering minio

## 4.5.0

  - Miguel Negrón
    - [99f02b0] Merge pull request #226 from redBorder/bugfix/#19144_missing_nginx_confd_files
    - [917b21b] Merge branch 'development' into bugfix/#19144_missing_nginx_confd_files
  - David Vanhoucke
    - [a5e7fda] remove files if service disabled
    - [06dc4b6] Merge remote-tracking branch 'origin/development' into bugfix/#19144_missing_nginx_confd_files
  - Miguel Negron
    - [617db93] Add outliers
    - [967cdc1] Calling add nginx conf

## 4.4.7

  - Rafael Gomez
    - [a50d54f] Changing riak service to s3
    - [787d0ae] Passing hd_services_current maxsize to druid-historical
    - [55d679c] First version of harddisk_services NG

## 4.4.6

  - Miguel Álvarez
    - [7930ce6] Make same check for logstatter and logstash to configure

## 4.4.5

  - Daniel Castro
    - [77547bd] create sudoers file before redborder-monitor install

## 4.4.4

  - ptorresred
    - [80dda4a] Redmine #19198: Change vault priority default filter

## 4.4.3

  - Juan Soto
    - [da722bb] Create and pass split_intrusion variables to logstash config (#216)

## 4.4.2

  - jnavarrorb
    - [72d2b00] Fix sensors info with all sensors (proxy childs too)
    - [87628c7] Fix parent_id to real_parent_id
    - [060f5d9] Fix open kafka port for all IPS
    - [a9a3efe] check if redborder_parent_id is nil or sensor at redborder_parent_id is not a proxy

## 4.4.1

  - JuanSheba
    - [8e22478] Add creation of the logrotate file with the template
    - [77bbbfb] Create Template

## 4.4.0

  - Miguel Negrón
    - [48ee415] Merge pull request #232 from redBorder/bugfix/#18169_rename_pmacctd_to_sfacctd_service

## 4.3.0

  - Miguel Negron
    - [8c6f578] Add rb-workers to service list

## 4.2.0

  - manegron
    - [90d4ca5] fix attribute

## 4.1.0

  - Miguel Negrón
    - [cdc5848] Merge pull request #221 from redBorder/feature/#18816_Split_Filter_Incident_Priority

## 4.0.2

  - Miguel Negron
    - [fd534ba] Fix minio_config

## 4.0.1

  - Daniel Castro
    - [4b6e062] Remove `get_monitor_in_proxy` and use `get_sensor_in_proxy` from task 19032
    - [d42b496] Search for sensors in proxy and enable vault if a vault sensor found

## 4.0.0

  - Miguel Negrón
    - [fa2f5c2] Merge pull request #223 from redBorder/improvement/#18961_service_list_without_chef

## 3.1.0

  - Miguel Negrón
    - [ab45adc] Merge pull request #217 from redBorder/bugfix/#18863_license_in_settings

## 3.0.0

  - Miguel Negrón
    - [334ed51] Merge pull request #211 from redBorder/improvement/boost_installation_stage_1
    - [52a09e9] Merge pull request #212 from redBorder/feature/add_mc_tool
    - [9a90ca7] Merge pull request #203 from redBorder/development
    - [1c23569] Merge pull request #202 from redBorder/development
    - [6ffe147] Solve conflic on mini_config
    - [7b966ba] Bump version
    - [570bced] Bump version
    - [62ebf24] Update configure.rb
    - [e9d74b4] add mc tool
    - [c0a9103] Bump version
    - [334ed51] Merge pull request #211 from redBorder/improvement/boost_installation_stage_1
    - [6ffe147] Solve conflic on mini_config
    - [7b966ba] Bump version
    - [c426557] Change mini config call
    - [9e8dc4d] Call add_mcli
    - [570bced] Bump version
    - [52a09e9] Merge pull request #212 from redBorder/feature/add_mc_tool
    - [62ebf24] Update configure.rb
    - [e9d74b4] add mc tool
    - [0d0699e] Fix lint
    - [d89d6c4] Fix lint
    - [c9a66d2] Fix typo
    - [7dfbd25] Put back get_pipelines in prepare
    - [c84d789] Put back get_pipelines in prepare
    - [ca80f21] Put back get_org in prepare
    - [c1b0c05] Extend libs in configure.rb
    - [cb4bcfb] Extend libs in configure.rb
    - [e02016e] Fix typo
    - [fac7de3] fix bugs and optimize configure.rb
    - [8ed9d57] Optimize rb-manager
    - [5b975d8] Fix typo
    - [1c37ad2] Dont run check_cgroup while installing
    - [f5e72c2] Fix typo
    - [ae380d2] fix bug related with cluster_install variable on prepare_system
    - [5a3fc4a] Dont run chef-client service till cluster is installed
    - [906f2eb] Remove hadoop & samza
    - [44700e9] Bump version
    - [9e67532] Add pre and postun to clean the cookbook
    - [9a90ca7] Merge pull request #203 from redBorder/development
    - [1c23569] Merge pull request #202 from redBorder/development
    - [c0a9103] Bump version
  - david vhk
    - [0d95408] Merge branch 'master' into development
    - [57e00e8] release 2.10.1 (#206)
  - David Vanhoucke
    - [484f2e2] release 2.10.2
    - [f9d5c6b] release 2.10.1
    - [c54069a] use descrfptive name
    - [6592bd1] remove blank line
    - [8b401f1] add method to activate the split of the traffic through logstash
  - nilsver
    - [e788b6b] Bugfix/18447 open port kafka public zone (#207)
  - Miguel Álvarez
    - [66ab004] Delete keepalived from memory services (#205)
  - Juan Soto
    - [533c53c] Merge pull request #204 from redBorder/development
    - [56d3541] Merge pull request #200 from redBorder/feature/#18681_split_traffic_with_logstash
  - JuanSheba
    - [5f2cea6] Release 2.10.0
    - [291b8a1] resolve conflicts
  - Rafael Gomez
    - [27ae44a] Release 2.9.1
    - [5f10c8f] Merge branch 'master' into bug/#18544_rb_clean_segments_not_working_and_its_not_being_call
    - [a20e4f6] Merge remote-tracking branch 'origin/master' into bug/#18544_rb_clean_segments_not_working_and_its_not_being_call
  - Rafa Gómez
    - [225809a] Merge pull request #192 from redBorder/bug/#18544_rb_clean_segments_not_working_and_its_not_being_call
  - jnavarrorb
    - [d39786a] Fix path to avoid cron_d action delete

## 2.12.0

  - manegron
    - [c426557] Change mini config call
    - [9e8dc4d] Call add_mcli
    - [570bced] Bump version
    - [52a09e9] Merge pull request #212 from redBorder/feature/add_mc_tool
    - [62ebf24] Update configure.rb
    - [e9d74b4] add mc tool
    - [44700e9] Bump version
    - [9e67532] Add pre and postun to clean the cookbook
    - [9a90ca7] Merge pull request #203 from redBorder/development
    - [1c23569] Merge pull request #202 from redBorder/development
    - [c0a9103] Bump version
  - Miguel Negron
    - [570bced] Bump version
    - [62ebf24] Update configure.rb
    - [e9d74b4] add mc tool
    - [c0a9103] Bump version
  - Miguel Negrón
    - [52a09e9] Merge pull request #212 from redBorder/feature/add_mc_tool
    - [9a90ca7] Merge pull request #203 from redBorder/development
    - [1c23569] Merge pull request #202 from redBorder/development
  - david vhk
    - [0d95408] Merge branch 'master' into development
    - [57e00e8] release 2.10.1 (#206)
  - David Vanhoucke
    - [484f2e2] release 2.10.2
    - [f9d5c6b] release 2.10.1
    - [c54069a] use descrfptive name
    - [6592bd1] remove blank line
    - [8b401f1] add method to activate the split of the traffic through logstash
  - nilsver
    - [e788b6b] Bugfix/18447 open port kafka public zone (#207)
  - Miguel Álvarez
    - [66ab004] Delete keepalived from memory services (#205)
  - Juan Soto
    - [533c53c] Merge pull request #204 from redBorder/development
    - [56d3541] Merge pull request #200 from redBorder/feature/#18681_split_traffic_with_logstash
  - JuanSheba
    - [5f2cea6] Release 2.10.0
    - [291b8a1] resolve conflicts
  - Rafael Gomez
    - [27ae44a] Release 2.9.1
    - [5f10c8f] Merge branch 'master' into bug/#18544_rb_clean_segments_not_working_and_its_not_being_call
    - [a20e4f6] Merge remote-tracking branch 'origin/master' into bug/#18544_rb_clean_segments_not_working_and_its_not_being_call
  - Rafa Gómez
    - [225809a] Merge pull request #192 from redBorder/bug/#18544_rb_clean_segments_not_working_and_its_not_being_call
  - jnavarrorb
    - [d39786a] Fix path to avoid cron_d action delete

## 2.11.0

  - Miguel Negrón
    - [52a09e9] Merge pull request #212 from redBorder/feature/add_mc_tool
    - [9a90ca7] Merge pull request #203 from redBorder/development
    - [1c23569] Merge pull request #202 from redBorder/development
  - Miguel Negron
    - [62ebf24] Update configure.rb
    - [e9d74b4] add mc tool
    - [c0a9103] Bump version
  - manegron
    - [52a09e9] Merge pull request #212 from redBorder/feature/add_mc_tool
    - [62ebf24] Update configure.rb
    - [e9d74b4] add mc tool
    - [44700e9] Bump version
    - [9e67532] Add pre and postun to clean the cookbook
    - [9a90ca7] Merge pull request #203 from redBorder/development
    - [1c23569] Merge pull request #202 from redBorder/development
    - [c0a9103] Bump version
  - david vhk
    - [0d95408] Merge branch 'master' into development
    - [57e00e8] release 2.10.1 (#206)
  - David Vanhoucke
    - [484f2e2] release 2.10.2
    - [f9d5c6b] release 2.10.1
    - [c54069a] use descrfptive name
    - [6592bd1] remove blank line
    - [8b401f1] add method to activate the split of the traffic through logstash
  - nilsver
    - [e788b6b] Bugfix/18447 open port kafka public zone (#207)
  - Miguel Álvarez
    - [66ab004] Delete keepalived from memory services (#205)
  - Juan Soto
    - [533c53c] Merge pull request #204 from redBorder/development
    - [56d3541] Merge pull request #200 from redBorder/feature/#18681_split_traffic_with_logstash
  - JuanSheba
    - [5f2cea6] Release 2.10.0
    - [291b8a1] resolve conflicts
  - Rafael Gomez
    - [27ae44a] Release 2.9.1
    - [5f10c8f] Merge branch 'master' into bug/#18544_rb_clean_segments_not_working_and_its_not_being_call
    - [a20e4f6] Merge remote-tracking branch 'origin/master' into bug/#18544_rb_clean_segments_not_working_and_its_not_being_call
  - Rafa Gómez
    - [225809a] Merge pull request #192 from redBorder/bug/#18544_rb_clean_segments_not_working_and_its_not_being_call
  - jnavarrorb
    - [d39786a] Fix path to avoid cron_d action delete

## 2.10.3

  - Miguel Negrón
    - [9e67532] Add pre and postun to clean the cookbook
  - david vhk
    - [0d95408] Merge branch 'master' into development
  - David Vanhoucke
    - [484f2e2] release 2.10.2
    - [f9d5c6b] release 2.10.1
  - nilsver
    - [e788b6b] Bugfix/18447 open port kafka public zone (#207)
  - Miguel Álvarez
    - [66ab004] Delete keepalived from memory services (#205)

## 2.10.2

  - nilsver
    - [e788b6b] Bugfix/18447 open port kafka public zone (#207)

## 2.10.1

  - Miguel Álvarez
    - [66ab004] Delete keepalived from memory services (#205)

## 2.10.0

  - David Vanhoucke
    - [c54069a] use descrfptive name
    - [6592bd1] remove blank line
    - [8b401f1] add method to activate the split of the traffic through logstash

## 2.9.1
  - jnavarrorb
    - [d39786a] Fix path to avoid cron_d action delete

## 2.9.0
  - Vicente Mesa
    - Fix incident priority filter

## 2.8.0

  - Miguel Negrón
    - [83656ac] Merge pull request #195 from redBorder/feature/#18290_add_option_setup_cores_on_redborder-ai_will_use
  - Miguel Negrón
    - [ddbd865] Adapt redborder-ai
  - Pablo Pérez
    - [5702c72] Merge branch 'master' into feature/#18290_add_option_setup_cores_on_redborder-ai_will_use
    - [02fea0c] revert
    - [31334ef] condicional ternario
    - [808220d] fix
    - [b5ee662] parsing json
    - [59f513f] rename variable
    - [ee9ce9c] Modified value of allowed_cpu
    - [f8bb525] Added cpu variable of redborder-ai service

## 2.7.6

  - Miguel Negrón
    - [18d928f] Merge pull request #197 from redBorder/bugfix/#18648_dont_use_point_node_in_nginx
  - Miguel Negrón
    - [526894f] Add space
    - [1481bf1] Add node domain in etc/hosts

## 2.7.5

  - Pablo Pérez
    - [58e1061] Revert sync address assignment

## 2.7.4

  - Miguel Negrón
    - [d5fd4f7] Avoid upload cookbooks while we fix bug #18576

## 2.7.3

  - Miguel Negrón
    - [3ea1dac] Merge pull request #190 from redBorder/bugfix/18247_auth_token_not_accessible

## 2.7.2

  - Luis Blanco
    - [bf8d086] Merge remote-tracking branch 'origin/master' into feature/#16519_fix_ale_action_logic
    - [8154374] Merge remote-tracking branch 'origin/master' into feature/#16519_fix_ale_action_logic
    - [084dbd2] Merge remote-tracking branch 'origin/master' into feature/#16519_fix_ale_action_logic
    - [f2fc7eb] manage package and service based on sensor existence, instead of service status

## 2.7.1

  - Pablo Pérez
    - [3975465] fix spelling
    - [6911bae] check if is more than one node
    - [e1996b6] Add sync address to redborder-ai

## 2.7.0

  - Miguel Alvarez
    - [aac735d] Add cookbook rb chrony as dependency
    - [ee99d8c] Add chrony service

## 2.6.2

  - nilsver
    - [918fd9d] add rb_create_rsa to sudoers file

## 2.6.1

  - Miguel Negrón
    - [c0bf956] Merge pull request #177 from redBorder/feature/#18106_install_llamafile_as_service

## 2.6.0

  - David Vanhoucke
    - [c70c775] Bump release
    - [80162bb] run rb_upload_cookbooks when triggered

## 2.5.3

  - nilsver
    - [4195b55] Feature/18013 integrate mongodb (#176)
    - [4ebc4ec] Release 2.5.2
    - [afd6735] Merge pull request #170 from redBorder/bug/#17959_Add_memcached-hosts_to_druid_common_propiertes
  - David Vanhoucke
    - [80162bb] run rb_upload_cookbooks when triggered
  - jnavarrorb
    - [f011ad1] fix_memcached_hosts

## 2.5.2

  - jnavarrorb
    - [f011ad1] fix_memcached_hosts

## 2.5.1

  - Miguel Negrón
    - [6f3647b] Fix error service name on mem2incident

## 2.5.0

  - Pablo Pérez
    - [b0a6896] Added default value of node variable sso_enabled

## 2.4.0

  - Miguel Negrón
    - [b49dc76] Merge pull request #171 from redBorder/feature/incident_response
  - Luis Blanco
    - [d7eaeba] Release 2.3.1
    - [291aaab] Merge pull request #162 from redBorder/bugfix/17853_minio_cannot_stop
    - [adf0025] Merge remote-tracking branch 'origin/master' into bugfix/17853_minio_cannot_stop
    - [4f013bc] Merge remote-tracking branch 'origin/master' into bugfix/17853_minio_cannot_stop
  - Miguel Alvarez
    - [4681fe2] Fix default action of minio to do nothing when disabling

## 2.3.1

  - Miguel Alvarez
    - [4681fe2] Fix default action of minio to do nothing when disabling

## 2.3.0

  - Rafael Gomez
    - [db4f4be] Feature/#17820 add intrusion pipeline

## 2.2.2

  - Miguel Negrón
    - [10b3f6e] Update get_pipelines.rb
  - nilsver
    - [d3e9e40] fix linter
    - [9fd823c] fix bug mobility pipelines nil
    - [a97909b] add arubacentral-sensor
  - Miguel Negrón
    - [abe7d76] Release 2.2.1

## 2.2.1

  - nilsver
    - [a97909b] add arubacentral-sensor

## 2.2.0

  - nilsver
    - [0186ecc] add pipeline per monitor configuration
    - [b5d56c5] fix check if pipelines are active
    - [e557b19] add helper file
    - [64b9adc] monitor pipelines work with proxy too
  - Miguel Alvarez
    - [86e6e36] Add memcached hosts to the webui
    - [2be5b59] Fix configure clamscan
    - [2e0b86b] Add clamav

## 2.1.0

  - David Vanhoucke
    - [161b5dd] add library to get virtual ips
    - [32fe52b] add keepalived and balanced services

## 2.0.1

  - Miguel Alvarez
    - [d6ecac2][e748afe][2405993]  Fix lint issues
    - [292288d] Add hosts in node data
    - [fd63ad2] Fix prepare and configure
    - [ac54c02] Proper use of s3 hosts
    - [f08e447] Configure minio nodes and load balancer
    - [78f1562][4db8fa1][e101c2d][3220e71][4ec77f8][d89bd26][ed91ff3] Updates
    - [6e7680a] Delete resources/templates/default/minio.erb

## 2.0.0

  - Miguel Álvarez
    - [a28b728] Configure minio nodes and load balancer (#145)

## 1.9.3

  - Miguel Negrón
    - [a12be85] Improvement/fix lint (#148)

## 1.9.2

  - Miguel Negrón
    - [65696ef] configure not removing geoip. Geoip wont be in the list because is no longer a service

## 1.9.1

  - David Vanhoucke
    - [f22a469] add temporary variables in node.run_state
  - Miguel Negrón
    - [7d26b70] Update README.md
    - [d29155f] Update rpm.yml
    - [4a4efaa] Update metadata.rb
    - [1120885] Merge pull request #142 from redBorder/bugfix/missing_specific_dist_kernel_info_in_motd
    - [31682a0] Add full kernel release info in motd

## 1.9.0

  - Miguel Negrón
    - [ef94e3c] Add configure common cookbook call (#140)

## 1.8.0
  - David Vanhoucke
    - [c2df76a] add postfix service
  - Luis Blanco
    - [48c4142] add ale service in redborder full installation

## 1.7.10

  - nilsver
    - [f66e148] added conditional check on pipelines

## 1.7.9

  - Miguel Álvarez
    - [1c900b6] Update prepare_system.rb
    - [f9d986c] Update memory_services.rb
    - [546e802] rename to excluded_memory_services

## 1.7.8

  - nilsver
    - [ae88eb5] fix_logstash_crash

## 1.7.7

  - nilsver
    - [3268d47] imported logstash template from centos6

## 1.7.6

  - Miguel Álvarez
    - [10301b6] Add parition id for druid realtime
    - [17142d4] Use zookeeper.service instead of hardcoded localhost

## 1.7.5

  - Miguel Negrón
    - [0c6a59b] Change the way we get the sync IP using ip route

## 1.7.4
dvanhoucke
- add ipaddress sync for minio

## 1.7.3
vimesa
- Fix druid tiers

## 1.6.9
malvarez
- Add rbaioutliers & nginx config for it

## 0.0.22
eareyes
- Add rbale

## 0.0.21
eareyes
- Add n2klocd


## 0.0.20
eareyes
- Add rbnmsp

## 0.0.19
eareyes & vimesa
- Add rbsocial

## 0.0.18
  [Juan J. Prieto]
- Add logstash

## 0.0.17
  - cjmateos
    - b3b5edc Update changelog
    - 8fd399a Add attribute uploaded_s3
    - a5b29bb Add riak to service list
  - ejimenez
    - 7f4380d Fix postgresql integration
    - 2bd3b3c updated changelog
    - 2c676be fix merge issue
    - 0f3791e Add chef and postgresql
    - 1ec3186 Update CHANGELOG
    - 85d8ad4 Added memcached service
    - 4a1865a updated version
    - f628177 Fix indentation typo
    - 85d8ad4 Added memcached service
    - 0f3791e Add postgresql and chef

## 0.0.16
 [Enrique Jimenez]
- Add cdomain to hosts template

## 0.0.15
 [Enrique Jimenez]
- Typo on get_sensor lib
- Add chef-server/postgresql

## 0.0.14
 [Enrique Jimenez]
- Add cdomain as default attribute
- Add http2k
- Memory for druid services

## 0.0.13
 [Enrique Jimenez]
- Add druid broker, historical and middlemanager

## 0.0.12
 [Enrique Jimenez]
- Add druid overlord
- Enable/disable chef-client service by attribute

## 0.0.11
 [Enrique Jimenez]
- Add chef-client service

## 0.0.10
 [Enrique Jimenez]
- Add slash to druid services name
- Clean yum cache to upgrade packages

## 0.0.9
 [Enrique Jimenez]
- Passing memory to resources

## 0.0.8
 [Enrique Jimenez]
- Added memory_services
- Fixed redborder in lower case error in harddisk_services lib

## 0.0.7
 [Enrique Jimenez]
- set zk_hosts for kafka configuration
- integration for kafka

## 0.0.6
- [Enrique Jimenez] - Changel managers_info to cluster_info to get more readibility

## 0.0.5
- [Enrique Jimenez] - Kafka basic integration

## 0.0.4
- [Enrique Jimenez] - Added new library to manager disks

## 0.0.3
- [Enrique Jimenez] - Fixing attributes in zookeeper custom resource

## 0.0.2
- [Enrique Jimenez] - Added zookeeper integration

## 0.0.1
- [Enrique Jimenez] - Initial release of manager
