#version=RHEL9
graphical
cdrom
lang en_US.UTF-8
keyboard us
timezone UTC --utc
network --bootproto=dhcp --device=link --activate
selinux --enforcing
firewall --enabled --service=ssh
services --enabled=sshd,firewalld
rootpw --lock
# Intentionally omit partitioning and user configuration.
# Operator must select storage and create an administrator in Anaconda.
%packages
@^minimal-environment
openssh-server
firewalld
curl
%end
