cask "camswitch" do
  version "1.0,10"
  sha256 "bfe2d5d27b30723ec397c75586fd86a21352592e9bfb70be705a2a316ddd41e2"

  url "https://download.camswitch.app/CamSwitch-#{version.csv.first}-#{version.csv.second}.dmg"
  name "CamSwitch"
  desc "Screen recorder and multicamera live production studio"
  homepage "https://camswitch.app/"

  livecheck do
    url "https://camswitch.app/release-config.js"
    regex(%r{downloadUrl:\s*"https://download\.camswitch\.app/CamSwitch-(\d+(?:\.\d+)+)-(\d+)\.dmg}i)
    strategy :page_match do |page, regex|
      match = page.match(regex)
      "#{match[1]},#{match[2]}" if match
    end
  end

  depends_on arch: :arm64
  depends_on macos: ">= :tahoe"

  app "CamSwitch.app"
end
