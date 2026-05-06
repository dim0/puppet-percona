require 'digest/sha1'

# Legacy 3.x function shim — prefer lib/puppet/functions/mysql_password.rb.
module Puppet::Parser::Functions
  newfunction(:mysql_password, type: :rvalue) do |args|
    '*' + Digest::SHA1.hexdigest(Digest::SHA1.digest(args[0])).upcase
  end
end
