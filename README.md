# Metro Reservation - Nagios Prerequisite

A tiny Metro Reservation demo web application for practicing the SE external Nagios experiment.
It is intentionally lightweight: the purpose is to provide a running HTTP application that Nagios can monitor.

## 1. Run the Metro application

Requirements: Docker Desktop running.

From this folder:

```bash
docker build -t metro-reservation:1.0 .
docker run -d --name metro-app -p 8081:8080 metro-reservation:1.0
```

Open in a browser:

```text
http://localhost:8081/
```

Expected: Metro Reservation Demo page.

Check the container:

```bash
docker ps
docker logs metro-app
```

## 2. Pull and run Nagios

```bash
docker pull jasonrivers/nagios:latest
docker run -d --name nagios4 -p 8080:80 jasonrivers/nagios:latest
```

Open:

```text
http://localhost:8080/
```

Login:
- Username: `nagiosadmin`
- Password: `nagios`

## 3. Connect Nagios to the Metro app (HTTP monitoring)

For a simple same-host Docker practice, the Metro app is published on host port 8081.
Inside the Nagios container, use the Docker host gateway address:

```bash
docker exec -it nagios4 bash
```

Test the HTTP plugin from inside Nagios (if the host-gateway address is reachable):

```bash
/usr/local/nagios/libexec/check_http -I host.docker.internal -p 8081 -u / -s "Metro Reservation"
```

If the image's plugin path differs, locate it:

```bash
find / -name check_http 2>/dev/null
```

A successful check should report HTTP OK / status 200 and matching page text.

## 4. Add a Nagios host and HTTP service

Edit the example object configuration inside the Nagios container. First locate the active object file:

```bash
docker exec -it nagios4 bash
grep -n "cfg_dir\\|cfg_file" /opt/nagios/etc/nagios.cfg
ls /opt/nagios/etc/objects
```

Use the object file included by `nagios.cfg` (commonly `localhost.cfg`) and append a host/service definition.
Replace `localhost.cfg` below with the actual active file if your image differs.

```cfg
define host {
    use                     linux-server
    host_name               metro-app-server
    alias                   Metro Reservation Application Server
    address                 host.docker.internal
}

define service {
    use                     generic-service
    host_name               metro-app-server
    service_description      Metro Reservation HTTP
    check_command           check_http!-p 8081 -u / -s "Metro Reservation"
}
```

Check whether `check_http` is defined in `commands.cfg`:

```bash
grep -n "command_name.*check_http" /opt/nagios/etc/objects/commands.cfg
```

Validate the configuration:

```bash
/opt/nagios/bin/nagios -v /opt/nagios/etc/nagios.cfg
```

Reload/restart Nagios:

```bash
service nagios reload
```

If reload is unavailable in the image:

```bash
docker restart nagios4
```

Then refresh the dashboard and view Hosts / Services.

## 5. Test an alert

Stop the Metro application:

```bash
docker stop metro-app
```

Wait for the next check and view the service state in Nagios (CRITICAL/HTTP unavailable).

Start it again:

```bash
docker start metro-app
```

The service should return to OK after the next check.

## 6. CPU, memory, disk and uptime — important distinction

Nagios Core uses plugins for checks. `check_http` monitors web availability; it does NOT measure CPU, RAM, disk or uptime.

To monitor metrics on a separate application server, install/configure an agent such as NRPE or NCPA on that target and configure Nagios to run remote checks. Typical NRPE plugin checks include:

- CPU/load: `check_load`
- Disk: `check_disk`
- Uptime: `check_uptime` (availability depends on installed plugin set)
- Memory: commonly a platform-specific/custom plugin, e.g. `check_mem` or NCPA metrics

For a Docker-based exam, be clear whether the teacher wants the Nagios container's own local metrics or the Metro target server's metrics. Remote server metrics require an agent/remote plugin setup.

## GitHub upload

Create a new GitHub repository, for example `Metro-Reservation-Nagios-Prerequisite`.
Upload all files from this folder, or run:

```bash
git init
git add .
git commit -m "Add Metro Reservation Nagios prerequisite"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/Metro-Reservation-Nagios-Prerequisite.git
git push -u origin main
```

Replace `YOUR-USERNAME` with your GitHub username.
