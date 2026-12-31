sudo usermod -aG docker olena      # add to a group
sudo gpasswd -d olena docker       # remove from a group
sudo usermod -s /usr/sbin/nologin olena
sudo passwd -e olena               # change the password at the next login
