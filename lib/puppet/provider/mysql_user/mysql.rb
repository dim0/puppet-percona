require 'puppet/provider/package'

# Provider for mysql_user type.
# MySQL 8.0 removed the `password` column from mysql.user; authentication
# data now lives in `authentication_string`.  Users are created with the
# mysql_native_password plugin so that SHA1-based password hashes (generated
# by mysql_password()) remain compatible.
Puppet::Type.type(:mysql_user).provide(:mysql,
  parent: Puppet::Provider::Package) do

  desc 'Manages MySQL users via the mysql CLI.'

  commands mysql:      '/usr/bin/mysql'
  commands mysqladmin: '/usr/bin/mysqladmin'

  def self.instances
    users = []
    cmd = "#{command(:mysql)} mysql -NBe " \
          "'SELECT CONCAT(user,\"@\",host), authentication_string FROM user " \
          "WHERE plugin IN (\"mysql_native_password\",\"caching_sha2_password\",\"\")'"
    execpipe(cmd) do |process|
      process.each { |line| users << new(query_line_to_hash(line)) }
    end
    users
  end

  def self.query_line_to_hash(line)
    fields = line.chomp.split(/\t/)
    {
      name:          fields[0],
      password_hash: fields[1],
      ensure:        :present,
    }
  end

  def mysql_flush
    mysqladmin 'flush-privileges'
  end

  def query
    result = {}
    cmd = "#{command(:mysql)} -NBe " \
          "'SELECT CONCAT(user,\"@\",host), authentication_string FROM user " \
          "WHERE CONCAT(user,\"@\",host) = \"%s\"'" % @resource[:name]
    execpipe(cmd) do |process|
      process.each do |line|
        raise Puppet::Error, "Multiple results for user '#{@resource[:name]}'" unless result.empty?
        result = self.class.query_line_to_hash(line)
      end
    end
    result
  end

  def create
    mysql 'mysql', '-e',
          "CREATE USER '%s' IDENTIFIED WITH mysql_native_password AS '%s'" % [
            @resource[:name].sub('@', "'@'"),
            @resource.should(:password_hash),
          ]
    mysql_flush
  end

  def destroy
    mysql 'mysql', '-e', "DROP USER IF EXISTS '%s'" % @resource[:name].sub('@', "'@'")
    mysql_flush
  end

  def exists?
    !mysql('mysql', '-NBe',
           "SELECT '1' FROM user WHERE CONCAT(user,'@',host) = '%s'" % @resource[:name]).empty?
  end

  def password_hash
    @property_hash[:password_hash]
  end

  def password_hash=(string)
    mysql 'mysql', '-e',
          "ALTER USER '%s' IDENTIFIED WITH mysql_native_password AS '%s'" % [
            @resource[:name].sub('@', "'@'"),
            string,
          ]
    mysql_flush
  end
end
