cask "camswitch" do
  version "1.0,49"
  sha256 "0736eb67582d1f4c52ea18b8ab6cad2206c50ff3f0e95fda3a9c2f1d3acb0ab5"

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
