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
