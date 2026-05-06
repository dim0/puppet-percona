define percona::rights (
  String $database,
  String $user,
  String $password,
  String $host,
  Array  $priv,
  Enum['present','absent'] $ensure = 'present',
) {
  require percona::params

  if !defined(Mysql_user["${user}@${host}"]) {
    mysql_user { "${user}@${host}":
      password_hash => mysql_password($password),
      require       => File[$percona::params::config],
    }
  }

  mysql_grant { "${user}@${host}/${database}":
    privileges => $priv,
    require    => Mysql_user["${user}@${host}"],
  }
}
