# Shortest Path Forever Broker

Keep your active destination and journey status visible on a LibDataBroker bar in WoW Forever.

- Shows your destination and current travel status.
- Hover for more journey information.
- Left-click opens the world map; right-click opens the journey menu.

## Setup

Requires [Shortest Path Forever](https://www.curseforge.com/wow/addons/shortest-path-forever) and its ForeverCore library. Use a LibDataBroker display such as Bazooka and enable the **Shortest Path Forever** object.

[Source code](https://github.com/bhuddleston42/ShortestPathForeverBroker) · [Report an issue](https://github.com/bhuddleston42/ShortestPathForeverBroker/issues)

## Publishing

Push a stable annotated version tag matching the TOC, such as `v1.0.3`, to publish. GitHub Actions validates the source and packages a GitHub release; the connected CurseForge native packager handles the CurseForge Release file through its push webhook. No CurseForge publishing token belongs in this repository or its Actions secrets.

## Feedback

[Report an issue](https://github.com/bhuddleston42/ShortestPathForeverBroker/issues) with the addon version, expected behavior and Lua error if available.

## Testing

Release packaging and Lua syntax are checked automatically. Included regression tests use simulated game APIs. Real gameplay and combinations of third-party addons can expose additional issues; please report them.
