---
references:
    - requirements.md
---
# Windows to Mac Migration & IP Backup

## Remote Access Setup

- [x] 1. Create AnyDesk installation script for PowerShell if possible
  - [x] 1.1. Write download instructions (anydesk.com/download)
  - [x] 1.2. Show user how to install

## Microsoft 365 Data Export

- [x] 2. Export Outlook email history to PST file
  - [x] 2.1. Document Classic Outlook PST export (File > Export)
  - [x] 2.2. Document disabling Cached Exchange Mode for full history
  - [x] 2.3. Include calendar export in PST

- [x] 3. Export Teams chat history for audit
  - [x] 3.1. Define exactly what permissions needed (Purview etc) to collect data. Work assuming you can collect as much as is possible
  - [x] 3.2. Document Microsoft Purview eDiscovery export (admin method)
  - [x] 3.3. Document Content Search for 1:1 and group chats
  - [x] 3.4. Note: Teams Chat Exporter browser extension as fallback

- [x] 4. Export Teams channels data (if applicable)

- [x] 5. Download all OneDrive files to local folder
  - [x] 5.1. Document OneDrive sync client 'Download all files' method

- [x] 6. Export shared files and folders from OneDrive/SharePoint

- [x] 7. Find full company data (all files, particularly for US owned data) to export to the shared drive. This is a legal requirement as all data (owned by all users) is owned by this person. It should be scripted.

- [x] 8. Backup Desktop and Documents folders

## Mac Device Preparation

- [x] 9. Enable Remote Login (SSH) on target Mac

- [x] 10. Enable Screen Sharing on target Mac

- [x] 11. Configure firewall for remote access

- [x] 12. Create local admin account for tech support access

- [x] 13. Install Homebrew via newmac.sh script

- [x] 14. Install AnyDesk on Mac for reverse support if needed

## Network File Transfer

- [ ] 15. Enable Windows file sharing (SMB) for export folder
  - [ ] 15.1. Document Windows share setup (right-click > Properties > Sharing)
  - [ ] 15.2. Document finding Windows IP address

- [ ] 16. Create shared folder on Windows with all exported data

- [ ] 17. Mount Windows SMB share from Mac
  - [ ] 17.1. Create script for Mac SMB mount (mount_smbfs or Finder)

- [ ] 18. Copy files from Windows share to Mac local storage

- [ ] 19. Verify file integrity after transfer

## Scripts and Documentation

- [ ] 20. Create newmac.sh setup script
  - [ ] 20.1. Include Homebrew installation
  - [ ] 20.2. Include SSH/Screen Sharing enablement
  - [ ] 20.3. Include AnyDesk installation via brew

- [ ] 21. Create Windows backup script (PowerShell)
  - [ ] 21.1. Export Outlook PST programmatically
  - [ ] 21.2. Consolidate OneDrive, Desktop, Documents to export folder
  - [ ] 21.3. Create Windows share automatically

- [ ] 22. Create Mac file transfer script

- [ ] 23. Host scripts on GitHub with raw download links
  - [ ] 23.1. Provide wget/curl one-liner for script execution
  - [ ] 23.2. Document GitHub raw URL format

- [ ] 24. Create comprehensive step-by-step markdown guide
