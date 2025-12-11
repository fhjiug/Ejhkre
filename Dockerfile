FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install required packages
RUN apt-get update && apt-get install -y \
    sudo \
    tmate \
    qemu-system-x86 \
    qemu-system-x86_64 \
    openssh-client \
    curl \
    git \
    vim \
    ca-certificates \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Create user with sudo rights
RUN useradd -m -s /bin/bash dev \
    && echo "dev ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

USER dev
WORKDIR /home/dev

# Create start.sh directly inside container (NO external file needed)
RUN bash -c 'cat << EOF > /home/dev/start.sh
#!/bin/bash

echo "Starting tmate session..."

# Start tmate in foreground mode
tmate -F -v &
sleep 5

# Export connection info
tmate display -p "#{tmate_ssh}" > /home/dev/tmate_ssh.txt
tmate display -p "#{tmate_web}" > /home/dev/tmate_web.txt

echo "--------------------------------------"
echo " Tmate Ready"
echo " SSH: $(cat /home/dev/tmate_ssh.txt)"
echo " Web: $(cat /home/dev/tmate_web.txt)"
echo "--------------------------------------"

# Keep container alive
tail -f /dev/null
EOF'

RUN chmod +x /home/dev/start.sh

CMD ["/home/dev/start.sh"]
