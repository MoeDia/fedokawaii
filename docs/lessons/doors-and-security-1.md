---
id: doors-and-security-1
title: Doors, and who may knock
part: 1
minutes: 13
needs: [when-a-notice-asks]
standard: 2
software: fedokawaii 1
---
## remember
```quiz
q: Which command mends a program the desktop says is missing?
a: fedokawaii repair
```

## example
A list of everything on this PC that waits for a connection. ss prints it, and -tuln keeps it short.

```keys
Super+Return     a terminal opens
ss -tuln         the programs that listen, each with its address and port
```
```output
Netid State  Recv-Q Send-Q Local Address:Port Peer Address:Port
udp   UNCONN 0      0      0.0.0.0:53317      0.0.0.0:*
tcp   LISTEN 0      4096   127.0.0.1:11434    0.0.0.0:*
tcp   LISTEN 0      512    0.0.0.0:53317      0.0.0.0:*
```

## idea
A connection arrives at a number, and the number says which program should answer.

```term port
a numbered door on one machine, from 1 to 65535; a program listens at it
```
```term firewall
the rules that decide which connections from outside may reach a door
```

Most doors here are shut. No door is open to the internet. Doors such as the torrent client's 6881 and LocalSend's 53317 are open only to the private network at home. A program such as Prowlarr, while it runs, listens only on 127.0.0.1, an address that means this machine alone, so nobody outside can reach it.

## exercise
Warm-up: Predict first. A program listens on 127.0.0.1:9696. Can a phone on your home network reach it?

Real: Press [[Super+Return]]: a terminal opens. Type ss -tuln and press [[Enter]]. Read the Local Address column. Find a line whose address starts with 127.0.0.1. Find a line whose address starts with 0.0.0.0. Which of the two can another machine reach, if the firewall lets it through?

Stretch: Pick one listening port from the list. Find out which program owns it with ss -tulnp; put sudo and a space in front to see every user's programs. Say whether you expected it, and what you would do if you did not. Last, in your own words: why can a phone not reach 127.0.0.1:9696, yet reach 0.0.0.0:6881? Write three sentences in the file ~/notes/doors.txt: use nvim as before.

```hint
127.0.0.1 is this machine talking to itself. 0.0.0.0 means every address, so the network too.
```
```hint
Warm-up: no. Real: only 0.0.0.0, and the firewall must also allow its port. For the stretch, the p option adds the program name. An unknown program on an open door is a reason to look at once. Your own words should say: a port is a numbered door; 127.0.0.1 is this machine alone; 0.0.0.0 is every address; the firewall also decides; the internet reaches none.
```

## check
```check
ask: Which program here listens only on 127.0.0.1 and so cannot be reached from outside?
answer: Prowlarr
proof: grep -q 'Prowlarr, Ollama and the rest listen on this machine only' docs/fedokawaii-guide.md
```

## behind
A firewall is a list of rules in the kernel. A connection from outside is checked against it before any program sees it. From the internet, a door with no rule gets silence; at home, a refusal. This desktop has two lists, one for the whole internet and one for private addresses. The second is a little more open, because your own devices live there.

```picture
<svg viewBox="0 0 456 100" role="img" aria-label="the internet reaches nothing; the home network reaches the torrent port and LocalSend; this machine reaches all">
<g data-step="1"><rect class="line" x="8" y="12" width="130" height="30" rx="2"/><text class="ink" x="73" y="32" text-anchor="middle">internet: none</text></g>
<g data-step="2"><rect class="line" x="150" y="12" width="150" height="30" rx="2"/><text class="ink" x="225" y="32" text-anchor="middle">home: 6881, 53317</text></g>
<g data-step="3"><rect class="mark" x="312" y="12" width="136" height="30" rx="2"/><text class="mark" x="380" y="32" text-anchor="middle">here: 127.0.0.1</text></g>
</svg>
```

Peek: the doors open to your home network, as the firewall has them.

```peek
sudo firewall-cmd --zone=kawa-lan --list-ports
```

## mistakes
- Thinking a closed door means a safe program: keep both the firewall and updates.
- Opening a door to test something and leaving it open.
- Reading 0.0.0.0 as nothing: it means every address.

## quiz
```quiz
q: What is a numbered door on a machine called?
a: a port
q: Which address means this machine alone?
a: 127.0.0.1
q: Which command lists what listens?
a: ss -tuln
```

## next
Next: keeping the system healthy over time, a season's routine.

## checked
- firewalld, 2.5: https://firewalld.org/documentation/
- ss(8) of iproute2, 7.0: https://man7.org/linux/man-pages/man8/ss.8.html
