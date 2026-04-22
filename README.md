# Thousand Zen Reader Sect

This repo exists for one job:

- help TestFlight users set up the bridge server needed by the app

If you only have the app through TestFlight, you do not need Xcode.

## What the app needs

The app needs two things:

1. a bridge server URL
2. the Keiyoushi repository manifest

Repository manifest to add in the app:

```text
https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.min.json
```

## Fastest path

If someone already gave you a bridge URL, skip to `Using the app`.

If you are running your own bridge on a Mac, do this:

1. Install Docker Desktop
2. Open Docker Desktop and wait for it to finish starting
3. Download this repo or just the file `testflight_bridge_helper.sh`
4. In Terminal, run:

```bash
zsh ./testflight_bridge_helper.sh install
```

The script will:

- start the bridge in Docker
- print the Mac URL
- print the LAN URL for iPhone/iPad

## Using the app

In the app:

1. Open `Settings`
2. Paste the `Server URL`
3. Open `Manage extension repositories`
4. Add:

```text
https://raw.githubusercontent.com/keiyoushi/extensions/repo/index.min.json
```

5. Go to `Browse`
6. Open a source such as `Asura Scans`
7. Tap `Install & Open`

After that, you can browse manga and read normally.

## Which URL to use

If you are using the Mac build of the app:

```text
http://127.0.0.1:4567
```

If you are using the app on an iPhone or iPad:

```text
http://<your-mac-lan-ip>:4567
```

Example:

```text
http://192.168.1.129:4567
```

Important:

- do not use `127.0.0.1` on iPhone or iPad
- on iPhone/iPad, use the LAN URL printed by the script

## Bridge helper commands

Install and start:

```bash
zsh ./testflight_bridge_helper.sh install
```

Start again later:

```bash
zsh ./testflight_bridge_helper.sh start
```

Stop:

```bash
zsh ./testflight_bridge_helper.sh stop
```

Restart:

```bash
zsh ./testflight_bridge_helper.sh restart
```

Check status:

```bash
zsh ./testflight_bridge_helper.sh status
```

Show logs:

```bash
zsh ./testflight_bridge_helper.sh logs
```

Reset everything:

```bash
zsh ./testflight_bridge_helper.sh reset
```

## Common problems

### The app says the bridge is unavailable

Check:

- Docker Desktop is running
- the script finished successfully
- the `Server URL` in the app matches the URL printed by the script

### My iPhone cannot connect

Check:

- the iPhone and Mac are on the same Wi-Fi network
- you used the LAN URL from the script
- you did not use `127.0.0.1` on the phone

### I see a source, but no manga opens

Usually the source is not installed yet on the bridge.

Open the source and tap `Install & Open`.
