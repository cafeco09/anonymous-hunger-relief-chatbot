# Global Anonymous Hunger Relief Matcher

A simple static web app (suitable for GitHub Pages) that matches users to verified hunger-relief organizations **worldwide** based on their stated preferences.

## Features
- Loads organization data from `data.json` (acts as the lightweight backend)
- Keyword + region matching across global, regional, and national organizations
- Anonymous by default
- Optional reveal of the matched organization
- Suggested donation amounts + custom amount
- “Express Interest via Email” that opens a pre-filled mailto to the organization’s public contact

## Organizations included
Feeding America (US), World Food Programme, Global FoodBanking Network, World Central Kitchen, Action Against Hunger, Rise Against Hunger, Heifer International, Food for the Poor, India FoodBanking Network, FoodForward South Africa, and structure to add more.

## How to use
1. Open `index.html` (or visit the GitHub Pages site).
2. Describe what you want to support (e.g. “emergency meals in Asia”, “food banks in Africa”, “nutrition treatment”, “global disasters”).
3. Optionally reveal the organization, choose an amount, or send an interest email.

## GitHub Pages
Once pushed to the `main` branch of a public repository, enable Pages in Settings → Pages → Deploy from branch → `/ (root)`.

Impact data is drawn from publicly available organizational reports and websites. Contact emails are public-facing addresses and should be verified before any production use.

## Extending
Edit `data.json` to add more organizations. Update focus/regions arrays for better matching.
