Lab, not production.

# Lab 13. Camera isolation

Runbook section 10. A camera can ping `10.20.20.13` and cannot ping `1.1.1.1` before you start. If the WAN has no upstream, use a ping to `10.20.30.51` (an office PC) as the "should fail" test instead of `1.1.1.1`. Write down which target you used.

On core01, in `CCTV-IN`, the last line is `deny ip any any`. Insert a permit ahead of it so the camera can reach the office VLAN. Look at `show access-lists CCTV-IN` for the deny's sequence number and pick a number just below it. Example, if the deny is 60:

```text
ip access-list extended CCTV-IN
 50 permit ip any 10.20.30.0 0.0.0.255
```

From the camera, ping the office target. It should now work. That is the hole.

```text
ip access-list extended CCTV-IN
 no 50
```

Use the sequence number you actually added. Ping again. It should fail. The NVR ping should still work.

## My results

Date (UTC):

Target I used, and why:

What I changed:

Commands and output:

Cause, in one sentence:

What I put back:

Verification:
