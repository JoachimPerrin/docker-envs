# titre

Using [docker-ubuntu-sweb](https://github.com/AtsushiSaito/docker-ubuntu-sweb) by Atsushi Saito.
Install OpenHaptics library and driver for Phantom Haptic Touch.

# Prerequisites

- Docker v4.35 or higher
- Touch haptic device
- USB port
- 6GB of storage for the docker image

# Build

## Get docker image
```bash
docker build --platform=linux/amd64 -t docker-haptexp-vnc:jammy --build-arg TARGET_TAG=jammy .
docker run -p 6080:80 --rm -it --privileged docker-haptexp-vnc:jammy
```

## Configure USB/IP port

first, make sure you have rust installed
```bash
brew install rust
cargo build
```

Then follow this 
[official documentation](https://docs.docker.com/desktop/features/usbip/?uuid=880a108b-e8dc-4e93-98c5-508136ecd455%0A)


# Start the container


## First, launch the USB server in a first terminal:
```bash
env RUST_LOG=info cargo run --example host
```

## Then in a second one, run a container:
```bash
docker run --rm -it --privileged --pid=host alpine
```

In wich run the following:
```bash
nsenter -t 1 -m
```
Then:
```bash
usbip list -r host.docker.internal 
```
After what you should see:
```bash
Exportable USB devices
======================
 - host.docker.internal
      X-X-X: unknown vendor : unknown product (2988:0304)
           : /sys/bus/X/X/X
           : (Defined at Interface level) (00/00/00)
           :  0 - Human Interface Device / No Subclass / None (03/00/00)
```
Then follow with
```bash
usbip attach -r host.docker.internal -d X-X-X
```
You can check if the output of the following command is something like `hiddev0`
```bash
ls dev/usb
```

## In a third and last terminal
Run your actual container:
```bash
docker run -p 6080:80 --rm -it --privileged atsushisaito/docker-ubuntu-sweb:jammy
```

For convenience, you might want to add this as an alias in your ~/.bashrc or ~/.zshrc file
```bash
echo "# Alias to start a container from docker-vnc-openhaptics:jammy" >> ~/.zshrc
echo "alias haptexp=\"docker run --platform=linux/amd64 -p 6080:80 --rm -it --privileged docker-vnc-openhaptics:jammy \"" >> ~/.zshrc
source ~/.zshrc
```
_You may change zshrc to bashrc, personalize the name of the alias etc..._
To add a volume, you might want to add the flag:
```bash
-v /path/to/folder:/home/ubuntu/Desktop/Haptic-Exploration
```


Then, access [The container](http://localhost:6080) on your browser.

Once in the container, open a terminal and run 
```bash
lsusb
```
Where you should see: an ouptut like `Bus 00X Device 00Y: ID 2988:0304 3D Systems 3D Systems Haptic Device`
So run 
```bash
sudo chmod 666 /dev/bus/usb/001/003
```
_password is ubuntu by default_

then open a terminal, and compile + run the project
```bash 
cd /path/to/folder/experience/build
cmake ..
cmake --build .
./exp
```
