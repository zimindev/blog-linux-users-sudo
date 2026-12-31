# Linux Users, Groups and sudo: Who May Do What 👥

![Linux Users, Groups and sudo: Who May Do What](cover.png)

> Manage users in Linux: useradd, passwd, groups, sudo rules with visudo, su, locking accounts, system users and a login audit.

📖 Read on the blog: [blog.zimin.dev/linux-users-groups-sudo-passwd-useradd](https://blog.zimin.dev/linux-users-groups-sudo-passwd-useradd/)

▶️ Live demo: [zimindev.github.io/blog-linux-users-sudo](https://zimindev.github.io/blog-linux-users-sudo/)

Hi, friends! Linux was made for many people at one computer, and even on your laptop there are dozens of users: most of them are programs. In the demo we hire two employees, give one of them exactly one right and let the other go.

```bash
# who am I and what may I do
id
sudo whoami

# create people and a group
sudo groupadd editors
sudo useradd -m -s /bin/bash -G editors olena
sudo useradd -m -s /bin/bash max
id olena
tail -2 /etc/passwd

# allow Olena one command only
echo 'olena ALL=(root) NOPASSWD: /usr/sbin/nginx -t' | sudo tee /etc/sudoers.d/olena
sudo chmod 440 /etc/sudoers.d/olena
sudo visudo -c -f /etc/sudoers.d/olena

# try as Olena
sudo -u olena sudo -n nginx -t 2>&1 | tail -1
sudo -u olena sudo -n cat /etc/shadow

# Max leaves: lock, do not delete the files
sudo usermod -L -e 1 max
sudo passwd -S max
```

## Where they live

`/etc/passwd`:

```text
olena:x:1001:1001:Olena:/home/olena:/bin/bash
name    uid  gid  comment home       shell
```

There have been no passwords in `/etc/passwd` for a long time. Their hashes are in `/etc/shadow`, and only root can read it. Number 0 is root, up to 999 are programs, people begin from 1000.

## Create

```bash
sudo adduser olena                 # Debian, Ubuntu: asks everything itself
sudo useradd -m -s /bin/bash olena # everywhere
sudo passwd olena
```

With `useradd` do not forget `-m`: without it there will be no home folder.

## Change

```bash
sudo usermod -aG docker olena      # add to a group
sudo gpasswd -d olena docker       # remove from a group
sudo usermod -s /usr/sbin/nologin olena
sudo passwd -e olena               # change the password at the next login
```

Without `-a` the command `usermod -G docker` will take away all the other groups, including `sudo`. It is a classic way to lose rights on your own server.

## sudo

Give full rights by adding to a group: `sudo` in Debian and Ubuntu, `wheel` in Fedora and Arch.

```bash
sudo command
sudo -u www-data php artisan cache:clear
sudo -i              # become root for a while
sudo -l              # what am I allowed to do
sudo -k              # forget the password now
```

## Separate rules

```bash
sudo visudo -f /etc/sudoers.d/deploy
```

```text
# who  from where = (as whom)  what
deploy ALL=(root) NOPASSWD: /usr/bin/systemctl reload nginx
```

Edit only through `visudo`: it checks the syntax. With a mistake in this file `sudo` will stop working completely.

Write full paths and exact arguments. And do not allow programs from which you can open a shell: `vim`, `less`, `find`, `tar`. The right to run `sudo vim` is the right to everything.

## Why not work as root

- A typo in `rm` touches your files and not the whole system.
- In the log you can see who did what: `journalctl _COMM=sudo`.
- A program from the internet does not get full power at once.

## Users for programs

```bash
sudo useradd --system --no-create-home --shell /usr/sbin/nologin myapp
```

Each service has its own. If a site is hacked, the attacker will not get to the database files.

## A person leaves

```bash
sudo usermod -L -e 1 max          # lock the password and the account
sudo pkill -KILL -u max           # close everything that is running
sudo crontab -r -u max            # remove the timetable
sudo find / -user max 2>/dev/null
```

Locking a password alone does **not** stop a login by an SSH key, that is why there is `-e 1`: the account has expired. Delete with `userdel -r` after you have checked the files.

## Who has been here

```bash
who
last -10
sudo lastb -10       # failed attempts
awk -F: '$3 == 0' /etc/passwd     # there must be one line, root
```

## Code examples

The demo is in `index.html`, `style.css` and `script.js`. It runs a real Linux in the browser with [v86](https://github.com/copy/v86) and the system from [blog-linux-playground](https://github.com/zimindev/blog-linux-playground). All snippets from the article as separate files:

- [01-intro.sh](examples/01-intro.sh)
- [02-where-they-live.txt](examples/02-where-they-live.txt)
- [03-create.sh](examples/03-create.sh)
- [04-change.sh](examples/04-change.sh)
- [05-sudo.sh](examples/05-sudo.sh)
- [06-separate-rules.sh](examples/06-separate-rules.sh)
- [07-separate-rules.txt](examples/07-separate-rules.txt)
- [08-users-for-programs.sh](examples/08-users-for-programs.sh)
- [09-a-person-leaves.sh](examples/09-a-person-leaves.sh)
- [10-who-has-been-here.sh](examples/10-who-has-been-here.sh)

---

Author: [Sasha Zimin](https://zimin.dev) · Blog: [blog.zimin.dev](https://blog.zimin.dev)
