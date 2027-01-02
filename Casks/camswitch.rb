cask "camswitch" do
  version "1.0,128"
  sha256 "a9876257013252fcb369d81f26a3dff8bea75fc2b253386b5100e173dba34bfe"

  url "https://download.camswitch.app/CamSwitch-#{version.csv.first}-#{version.csv.second}.dmg"
  name "CamSwitch"
  desc "Screen recorder and multicamera live production studio"
  homepage "https://camswitch.app/"

  livecheck do
    url "https://camswitch.app/version.json"
    strategy :json do |json|
      "#{json["version"]},#{json["build"]}"
    end
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "CamSwitch.app"
end
