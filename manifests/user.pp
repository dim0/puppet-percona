define percona::user (
  String  $password,
  String  $database,
  Enum['present','absent'] $ensure = 'present',
  String  $host = 'localhost',
) {
  $defaults_file = $facts['os']['family'] ? {
    'Debian' => '--defaults-file=/etc/mysql/debian.cnf',
    default  => '',
  }

  case $ensure {
    'present': {
      exec { "MySQL: create user ${name}":
        command => "mysql ${defaults_file} --execute=\"GRANT ALL PRIVILEGES ON ${database}.* TO '${name}'@'${host}' IDENTIFIED BY '${password}' WITH GRANT OPTION;\";",
        require => Class['percona::service'],
        unless  => "mysql --user=${name} --password=${password} --database=${database} --host=${host} --execute='SELECT 1'",
      }
    }
    'absent': {
      exec { "MySQL: drop user ${name}":
        command => "mysql ${defaults_file} --execute=\"DROP USER IF EXISTS '${name}'@'${host}';\";",
        require => Class['percona::service'],
        onlyif  => "mysql --user=${name} --password=${password} --execute='SELECT 1'",
      }
    }
    default: {}
  }
}
