require 'package'

class Crew_launcher < Package
  description 'Add Chromebrew app to launcher'
  homepage 'https://github.com/chromebrew/crew-launcher'
  version '1.1-4'
  license 'GPL-3'
  compatibility 'aarch64 armv7l x86_64'
  source_url 'https://github.com/chromebrew/crew-launcher.git'
  git_hashtag version.split('-')[0]

  depends_on 'llvm16_lib'
  depends_on 'graphicsmagick'

  no_compile_needed
  print_source_bashrc

  def self.build
    File.write 'crew-launcher', <<~EOF
      #!/bin/bash
      exec ruby "#{CREW_PREFIX}/share/crew-launcher/main.rb" "$@"
    EOF
    File.write '10-crew-launcher', <<~EOF
      #!/bin/bash
      crew-launcher start-server
    EOF
  end

  def self.install
    downloader 'https://github.com/chromebrew/chromebrew/blob/master/images/brew.png',
               '68dc6f5a2f06a8b0d99974764846619404ae3ce815985a2d7f2a57dd400d470e'
    FileUtils.install 'brew.png',
                      "#{CREW_DEST_PREFIX}/share/crew-launcher/icon/brew.png",
                      mode: 0o644
    FileUtils.install "#{CREW_PREFIX}/lib/crew/lib/color.rb",
                      "#{CREW_DEST_PREFIX}/share/crew-launcher/lib/color.rb",
                      mode: 0o644
    FileUtils.install 'crew-launcher',
                      "#{CREW_DEST_PREFIX}/bin/crew-launcher",
                      mode: 0o755
    FileUtils.install '10-crew-launcher',
                      "#{CREW_DEST_PREFIX}/etc/bash.d/10-crew-launcher",
                      mode: 0o755
    FileUtils.rm_f %w[brew.png crew-launcher 10-crew-launcher]
    FileUtils.cp_r Dir['*'], "#{CREW_DEST_PREFIX}/share/crew-launcher/"
  end
end
