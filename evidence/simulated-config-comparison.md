# R01 configuration comparison — simulated

**Classification:** Synthetic teaching artifact. Not captured from a live router.

## Baseline (known-good)

```text
hostname R01
ip access-list standard OXIDIZED-SSH
 permit host 172.30.40.2
 deny any log
line vty 0 4
 login local
 transport input ssh
 access-class OXIDIZED-SSH in
end
```

## Fault-injected state

```text
hostname R01
ip access-list standard OXIDIZED-SSH
 permit host 172.30.40.99
 deny any log
line vty 0 4
 login local
 transport input ssh
 access-class OXIDIZED-SSH in
end
```

## Recovered state

```text
hostname R01
ip access-list standard OXIDIZED-SSH
 permit host 172.30.40.2
 deny any log
line vty 0 4
 login local
 transport input ssh
 access-class OXIDIZED-SSH in
end
```

## Comparison result

| Comparison | Result |
|---|---|
| Baseline vs fault | Different: one ACL permit address changed |
| Baseline vs recovered | Identical in this synthetic example |
| Fault vs recovered | Different: ACL permit address restored |

A real validation should compare the actual collected files, not these illustrative samples. Confirm device syntax and platform support before applying any configuration.
