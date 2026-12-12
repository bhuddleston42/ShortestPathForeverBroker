# Shortest Path Forever Broker

Keep your active destination and journey status visible on a LibDataBroker bar in WoW Forever.

![Active destination and travel estimate](https://media.forgecdn.net/attachments/2316/3/spf-broker-route-png.png)

- Shows your destination and current travel status.
- Hover for more journey information.
- Left-click opens the world map; right-click opens the journey menu.
- With a RestedXP guide active, choose **Route to current RXP step** in the journey menu to travel to its current waypoint.

## Setup

Requires [Shortest Path Forever](https://www.curseforge.com/wow/addons/shortest-path-forever) and its ForeverCore library.

## What's a broker?

A broker is a small icon or live readout from an addon. Choose **Shortest Path Forever** to see your destination and journey status.

- **Ellesmere UI** — In Data Bars, add a **Broker Plugin** block and choose the source.
- **Daylight** — Pick the broker for a **Data Texts** slot in the Info Panel.
- **Standalone bars** — Try the new [Broker Warden](https://github.com/bhuddleston42/BrokerWarden), Titan Panel or Bazooka. One display is enough.

[Source code](https://github.com/bhuddleston42/ShortestPathForeverBroker) · [Report an issue](https://github.com/bhuddleston42/ShortestPathForeverBroker/issues)

## Publishing

Push a stable annotated version tag matching the TOC, such as `v1.0.3`, to publish. GitHub Actions validates the source and packages a GitHub release; the connected CurseForge native packager handles the CurseForge Release file through its push webhook. No CurseForge publishing token belongs in this repository or its Actions secrets.

## Feedback

[Report an issue](https://github.com/bhuddleston42/ShortestPathForeverBroker/issues) with the addon version, expected behavior and Lua error if available.

## Testing

Release packaging and Lua syntax are checked automatically. Included regression tests use simulated game APIs. Real gameplay and combinations of third-party addons can expose additional issues; please report them.
