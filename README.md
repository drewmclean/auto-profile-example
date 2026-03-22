# AutoProfileExample

Example iOS app that emits `os_signpost` intervals simulating a realistic app launch. Used by [xcagent](https://github.com/drewmclean/xcagent) to test trace recording, extraction, and performance comparison.

## Signpost Profile System

All signpost durations are controlled by `SignpostProfile.swift` — a struct with `ClosedRange<Int>` values (milliseconds) for every signpost interval.

### Presets

| Preset | Description |
|--------|-------------|
| `.baseline` | Default — well-performing app launch (~800-1200ms) |
| `.regression` | Slower network + database (feedFetch 2x, persistentStore 1.5x) |
| `.optimized` | Faster auth + images (tokenRefresh 0.3x, imageDecode 0.3x) |

### Changing the active profile

Edit `AppLaunchSimulator.swift`:

```swift
static var profile: SignpostProfile = .baseline  // ← change this
static var speed: SimulationSpeed = .normal      // ← and/or this
```

Commit and tag to create a new performance state in git history.

### SimulationSpeed

Orthogonal to profiles — scales all timings uniformly:

| Speed | Multiplier | Use case |
|-------|-----------|----------|
| `.fast` | 0.5x | Quick CI runs |
| `.normal` | 1.0x | Default |
| `.slow` | 2.0x | Simulate loaded device |
| `.crawl` | 3.0x | Stress test (capped at 5s total) |

### Randomization

Each simulation run:
1. Picks a random base value from each timing range
2. Multiplies by the speed factor
3. Each individual signpost call adds ±10% jitter

This produces realistic variance between runs while keeping relative proportions consistent.

## Git History

This repo's commit history represents distinct performance states. Tags mark "releases" that xcagent can build, record, and compare:

```
git tag -l    # list available performance states
git diff v1.0 v1.1  # see what changed between versions
```
