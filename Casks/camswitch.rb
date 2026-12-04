cask "camswitch" do
  version "1.0,11"
  sha256 "aeff038a9428c240fafbf813e330b79696383026b3e9541e8d3873a8705aa3e6"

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
