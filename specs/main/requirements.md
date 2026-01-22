1. Create a script or instruction set to install anydesk.com for a windows user. The free version should suffice. They will be guided by a user on mac OS.
2. Provide discrete step by step instructions to connect from the mac device to the target (client anydesk) device.
3. Provide a way to paste a script for a user: they can use curl or wget - and need an admin password. They'll use something like wget www.github.com/troobit/workscripts/macos/newmac.sh | exec - or similar. I need to be able to copy or tell someone to type this.
4. We need a way to enable remote login or remote desktop from a mac OS device. It will be a new mac device, enrolled to an account - but not the account we will be using.
Assume homebrew is installed (part of the setup script).
Allow for either remote ssh or direct desktop sharing.
Provide instructions for a windows user to completely back up, and export their microsoft outlook calendar, email history, teams history, desktop files and one drive data, to a single location. This can then be pushed to an external cloud storage, or to a local network drive, in this case, a new macbook pro.
Provide installation scripts using newmac.sh as a starting point - this can be used to help connect a user. We need to get them to use smb or mnt to mount a network drive, (from the windows device on the same network), and copy files from the windows device to the mac device.
The codebase needs to be primarily markdown, but also scripts to provide to users via direct links or pastebin.
Users need to be able to use anydesk from mac os device to windows device.
