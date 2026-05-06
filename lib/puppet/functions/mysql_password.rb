require 'digest/sha1'

# Returns the MySQL-compatible SHA1 password hash (*HASH) for the given
# plaintext string, identical to MySQL's own PASSWORD() function.
Puppet::Functions.create_function(:mysql_password) do
  dispatch :mysql_password do
    param 'String', :password
    return_type 'String'
  end

  def mysql_password(password)
    '*' + Digest::SHA1.hexdigest(Digest::SHA1.digest(password)).upcase
  end
end
