define percona::database (
  Enum['present','absent'] $ensure = 'present',
) {
  require percona::params

  mysql_database { $name:
    ensure  => $ensure,
    require => File[$percona::params::config],
  }
}
