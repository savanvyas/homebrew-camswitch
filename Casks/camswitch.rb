cask "camswitch" do
  version "1.0,48"
  sha256 "d96d3f2bff3ba1a5a1b208654b7301b9a37742d32a59a82a80e08bda648ae8f2"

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
  depends_on macos: :tahoe

  app "CamSwitch.app"
end
