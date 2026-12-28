#!/usr/bin/env bash
# Apply macOS preferences. Run by "bootstrap.sh --macos", or on its own.
# Adapted from https://github.com/mathiasbynens/dotfiles/blob/main/.macos

source "$HOME/.dotfiles/functions.sh"

# An open settings window can overwrite these changes.
osascript -e 'tell application "System Settings" to quit'

sudo -v

defaults_write() {
    echo "  defaults write $*"
    defaults write "$@"
}

prt "dock"
defaults_write com.apple.dock orientation -string right
defaults_write com.apple.dock tilesize -int 32
defaults_write com.apple.dock magnification -bool true
defaults_write com.apple.dock largesize -int 64
defaults_write com.apple.dock autohide -bool true
defaults_write com.apple.dock autohide-delay -float 0
defaults_write com.apple.dock autohide-time-modifier -float 0.25
defaults_write com.apple.dock expose-animation-duration -float 0.1
defaults_write com.apple.dock launchanim -bool false
defaults_write com.apple.dock minimize-to-application -bool true
defaults_write com.apple.dock show-process-indicators -bool true
defaults_write com.apple.dock showhidden -bool true
defaults_write com.apple.dock mouse-over-hilite-stack -bool true
defaults_write com.apple.dock enable-spring-load-actions-on-all-items -bool true
defaults_write com.apple.dock showAppExposeGestureEnabled -bool true

prt "finder"
chflags nohidden ~/Library
defaults_write com.apple.desktopservices DSDontWriteNetworkStores -bool true # no .DS_Store on network volumes
defaults_write com.apple.finder FXPreferredViewStyle -string Nlsv            # list view
defaults_write com.apple.finder FXPreferredGroupBy -string "Date Created"
defaults_write com.apple.finder NewWindowTarget -string PfHm                 # new windows open the home folder
defaults_write com.apple.finder NewWindowTargetPath -string "file://$HOME/"
defaults_write com.apple.finder ShowStatusBar -bool true
defaults_write com.apple.finder ShowMountedServersOnDesktop -bool true
defaults_write com.apple.finder QLEnableTextSelection -bool true
defaults_write com.apple.finder QuitMenuItem -bool true
defaults_write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults_write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults_write com.apple.finder WarnOnEmptyTrash -bool false
defaults_write com.apple.frameworks.diskimages auto-open-ro-root -bool true  # open a window when a volume mounts
defaults_write com.apple.frameworks.diskimages auto-open-rw-root -bool true
/usr/libexec/PlistBuddy -c "Set :DesktopViewSettings:IconViewSettings:showItemInfo true" ~/Library/Preferences/com.apple.finder.plist

prt "general"
defaults_write -g AppleShowAllExtensions -bool true
defaults_write -g AppleShowScrollBars -string Always
defaults_write -g AppleScrollerPagingBehavior -int 1       # jump to the clicked spot
defaults_write -g NSTableViewDefaultSizeMode -int 1        # small sidebar icons
defaults_write -g NSQuitAlwaysKeepsWindows -bool true      # reopen windows
defaults_write -g NSNavPanelExpandedStateForSaveMode -bool true
defaults_write -g PMPrintingExpandedStateForPrint -bool true
defaults_write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults_write -g AppleFontSmoothing -int 2
defaults_write com.apple.screencapture disable-shadow -bool true
defaults_write com.apple.screensaver askForPassword -int 1
defaults_write com.apple.screensaver askForPasswordDelay -int 0
defaults_write com.apple.NetworkBrowser BrowseAllInterfaces -bool true # AirDrop over Ethernet
sudo defaults write /Library/Preferences/com.apple.loginwindow AdminHostInfo HostName
sudo scutil --set HostName "xuru.mbp.local"

prt "keyboard"
defaults_write -g AppleKeyboardUIMode -int 1
defaults_write -g ApplePressAndHoldEnabled -bool false     # repeat keys instead of showing accents
defaults_write -g KeyRepeat -int 2
defaults_write com.apple.BezelServices kDim -bool true
defaults_write com.apple.BezelServices kDimTime -int 300

prt "trackpad"
for domain in com.apple.driver.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    defaults_write "$domain" Clicking -bool true           # tap to click
    defaults_write "$domain" TrackpadThreeFingerDrag -int 0
done
defaults_write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadCornerSecondaryClick -int 2
defaults_write com.apple.driver.AppleBluetoothMultitouch.trackpad USBMouseStopsTrackpad -bool true

prt "power and security"
sudo pmset -a hibernatemode 0            # don't save memory to disk on sleep
sudo pmset -a destroyfvkeyonstandby 1    # clear the FileVault key on standby
security set-keychain-settings -l        # lock the keychain on sleep

for app in Finder Dock SystemUIServer; do
    killall "$app" >/dev/null 2>&1
done
