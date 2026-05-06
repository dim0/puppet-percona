# Define: percona::slave
#
# Configures a MySQL replication replica.
# Uses CHANGE REPLICATION SOURCE TO (MySQL 8.0+ syntax).
#
# Example:
#   percona::slave { 'replica':
#     masterhost     => '10.0.0.1',
#     masteruser     => 'repl',
#     masterpassword => 'secret',
#   }
#
define percona::slave (
  Enum['present','absent'] $ensure         = 'present',
  Optional[String]         $masterhost     = undef,
  Optional[String]         $masteruser     = undef,
  Optional[String]         $masterpassword = undef,
  Optional[String]         $masterlog      = undef,
  Optional[Integer]        $masterlogpos   = undef,
) {
  require percona::params

  if $masterhost and $masterhost != 'none' {
    $source_log_clause = $masterlog ? {
      undef   => '',
      default => ", SOURCE_LOG_FILE='${masterlog}', SOURCE_LOG_POS=${masterlogpos}",
    }

    exec { "percona::slave::${name}":
      command => "mysql --defaults-file=${percona::params::config} -e \
\"CHANGE REPLICATION SOURCE TO \
SOURCE_HOST='${masterhost}', \
SOURCE_USER='${masteruser}', \
SOURCE_PASSWORD='${masterpassword}'${source_log_clause}; \
START REPLICA;\"",
      unless  => "mysql --defaults-file=${percona::params::config} -NBe \
\"SHOW REPLICA STATUS\\G\" | grep -q 'Replica_IO_Running: Yes'",
      require => Class['percona::service'],
    }
  }
}
