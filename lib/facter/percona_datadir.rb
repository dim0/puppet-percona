Facter.add('percona_datadir', type: :simple) do
  setcode do
    xtrabackup = Facter::Core::Execution.which('xtrabackup')
    if xtrabackup
      output = Facter::Core::Execution.execute(
        "#{xtrabackup} --print-defaults 2>/dev/null",
        on_fail: nil,
      )
      if output
        match = output.match(/^\s*datadir\s*=\s*(.+)$/)
        match ? match[1].strip : 'error: datadir not found'
      else
        'error: datadir not found'
      end
    else
      'error: xtrabackup is not installed'
    end
  end
end
