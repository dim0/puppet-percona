require 'rake'
require 'rspec/core/rake_task'
require 'puppet-lint'

RSpec::Core::RakeTask.new(:spec) do |t|
  t.pattern    = 'spec/**/*_spec.rb'
  t.rspec_opts = '--format documentation --color'
end

PuppetLint::RakeTask.new(:lint) do |t|
  t.ignore_paths = ['spec/**/*.rb', 'vendor/**/*.rb']
end

task default: [:spec, :lint]
