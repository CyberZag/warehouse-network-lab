Lab, not production.

# Ticket template

Copy this into a new file under `labs/` or into your notes when you work a fault. One ticket per fault. Fill it with the commands you ran and the output you saw. Do not write "fixed the network" with no command under it.

Do not put passwords, VPN profiles, or certificates in a ticket.

```text
Summary:
<one line. Example shape: user01 has no IPv4 address>

User:
<user01, guest01, vpnuser01, or whoever reported it>

What was reported:
<their words, not your guess about the cause>

Steps to reproduce:
<what you did to see the same thing>

What I checked:
<commands, in the order you ran them, and what they showed.
 Paste the output. Include the check that passed just before
 the check that failed, so the next person knows how far you got.>

Fix:
<the one change you made. If you made a second change, say why
 the first one was put back.>

Verification:
<the command that shows it works now, and the output>

Time:
<start and end, or how long it took>
```

A finished ticket has enough that another person can repeat the checks without asking you. The exercise sheets have a My results section in the same shape. Those sections stay empty until you do the exercise.
