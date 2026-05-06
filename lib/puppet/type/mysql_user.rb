Puppet::Type.newtype(:mysql_user) do
  @doc = 'Manage a MySQL/Percona database user.'

  ensurable

  newparam(:name) do
    desc "The user in 'username@hostname' form."

    validate do |value|
      # MySQL 5.7.8+ raised the username limit from 16 to 32 characters
      if value.split('@').first.size > 32
        raise ArgumentError, 'MySQL usernames are limited to 32 characters'
      else
        super
      end
    end
  end

  newproperty(:password_hash) do
    desc 'The password hash. Generate with the mysql_password() function.'
  end
end
