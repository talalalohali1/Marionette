# Control and wake a Mac from iPhone over cellular

## Connect while the Macs are awake

1. Connect Tailscale on the iPhone and both Macs using the same personal account. On each Mac, approve the Tailscale network extension if macOS asks.
2. On each Mac, open **System Settings › General › Sharing › Screen Sharing**. Allow your own Mac user. The iPhone reaches the Macs through Tailscale without changing the building router.
3. In Marionette, save a connection for each Mac. Use its Tailscale name or IP as the host, and its macOS account to sign in. Leave the connection mode on **Automatic** and the SSH tunnel off so High Performance can use UDP. **Adaptive** quality applies when Marionette uses Standard.
4. On the iPhone, switch off Wi-Fi in Settings, keep Tailscale connected and open each saved Mac. Drag a window, scroll a long page and type a sentence. Lock and unlock the phone, then reconnect. This tests the mobile route while sleep is out of the picture.

## Set up the Duo display and input

Choose **Computer’s Displays** to control the desktop on the Mac’s monitor. For a desktop shaped for the Duo, choose **Fit This Device** and enable **Retina**. Start with one display. **Scale to Fit** brings the whole desktop back after zooming.

When menus are too small in book position, edit the saved Mac, open **Display** and turn on **Larger Text** under **Fit This Device**. On the next High Performance connection, the Mac draws fewer logical points in the same pane. In the app’s **Settings**, **Scrolling Speed** adjusts how far a two-finger swipe moves the document independently of **Trackpad Speed**.

With a vertical hinge, Marionette automatically fits the whole desktop to one page in full screen. The other page holds the Mac keyboard and trackpad. The picture stays in place while you point, drag or type. A desktop with a different aspect ratio has black space around it. Unfold the Duo and the desktop expands across both pages. Opening the keyboard in this position fits the picture above the keys. With a horizontal hinge, the desktop sits above the controls.

Move the pointer with one finger on the trackpad. To scroll a document, place the pointer over its window and swipe with two fingers. To drag a window, place the pointer over its title bar, hold one finger until the long press registers, then move it. Switch to **Direct Input** to touch the picture itself.

When the Mac has multiple displays, open **More › View › Display** to choose the one shown on the Duo. In book and fully open positions, pushing the pointer against an edge keeps that display on screen.

## Wake a sleeping Mac

The iPhone contacts an awake device over Tailscale. That device, the relay, sends the wake packet on the target’s local network. An awake Mac Studio can relay to the MacBook. To wake either Mac when both are sleeping, use a separate always-on relay on the same local network. A shared building Wi-Fi name alone does not establish that devices can reach each other. [Tailscale’s wake-on-LAN guide](https://tailscale.com/blog/wake-on-lan-tailscale-upsnap)

1. Enable **Wake for network access** on each target Mac. On the MacBook, look in **Battery › Options** and connect its power adapter. On the Studio, look in **Energy**. Copy the hardware address for the interface each Mac uses on this network. [Apple’s wake settings](https://support.apple.com/en-gb/guide/mac-help/mh27905/mac)
2. The relay needs Tailscale, an SSH server and `/usr/bin/perl`. On a Mac relay, turn on **Remote Login** for your user in Sharing settings. Keep the relay awake while away.
3. Open **Wake MacBook.shortcut** and **Wake Mac Studio.shortcut** on the iPhone. Each shortcut asks for the target’s hardware address, the relay’s Tailscale name or IP, and the relay login. In the shortcut’s **Run Script over SSH** action, open the SSH key settings and copy the public key. Add it to that login’s `~/.ssh/authorized_keys` on the relay.
4. With the relay awake, let one target sleep. From cellular, run its shortcut, allow time for the Mac to wake, then select it in Marionette. Repeat for the other target. A successful shortcut run confirms the relay sent the packet. Reaching the desktop confirms the wake. If SSH works but wake fails, check the hardware address, power setting and whether the building Wi-Fi permits local broadcasts between your devices.

To generate both signed shortcut files from this checkout on a Mac, run `python3 Tools/wake-shortcuts/make-shortcuts.py ~/Downloads/Marionette-Wake`. Transfer them to the iPhone using AirDrop or Files.
