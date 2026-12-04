# CamSwitch for Homebrew

Install [CamSwitch](https://camswitch.app/) on an Apple silicon Mac with macOS 26 or later.

```sh
brew install --cask savanvyas/camswitch/camswitch
```

This tap uses CamSwitch's original Developer ID-signed, notarized installer. If you already have CamSwitch in Applications, use the [website's update path](https://camswitch.app/download/) for that copy. CamSwitch includes a seven-day trial. Use the app or the [CamSwitch website](https://camswitch.app/pricing/) to buy and activate a license. macOS asks for approval when you enable CamSwitch Camera.

## Updating the cask

When CamSwitch releases a new public installer, update the version and build in the cask together with the SHA-256 of the new disk image. Run `brew livecheck --cask ./Casks/camswitch.rb` to compare the cask with the current download and `brew fetch --cask ./Casks/camswitch.rb` to verify the installer checksum.
