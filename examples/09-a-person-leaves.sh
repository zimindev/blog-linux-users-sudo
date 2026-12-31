sudo usermod -L -e 1 max          # lock the password and the account
sudo pkill -KILL -u max           # close everything that is running
sudo crontab -r -u max            # remove the timetable
sudo find / -user max 2>/dev/null
