#!/bin/bash
PROJECT_DIR="/workspace/hackathons-2026/projects/small-hackathons/polkadot-solidity"
LOG_FILE="$PROJECT_DIR/rework-agent.log"
export PATH="$HOME/.local/bin:$PATH"
source ~/.bashrc 2>/dev/null

PROMPT='You are redesigning a hackathon webapp frontend. The current webapp/index.html works (wallet connect, buy/sell tokens, price chart) but looks like generic AI slop — dark-only, monospace everything, gradient headers, #e6007a pink.

YOUR MISSION: Completely rework the visual design of webapp/index.html while preserving ALL JavaScript functionality (wallet connect, contract interactions, ethers.js logic, ABIs, addresses). The web3 code must work exactly as before.

DESIGN REQUIREMENTS:

1. READ /workspace/web-design-samples/swiss.html for style inspiration. Use Swiss/International style — clean grid, strong typography hierarchy, lots of whitespace, no gradients, no rounded-everything.

2. Light/dark mode with AUTO-DETECT + TOGGLE. Light is default. Use this exact pattern:
   :root { --bg: #faf8f5; --text: #2d2a26; ... } /* light default */
   @media (prefers-color-scheme: dark) { :root:not([data-theme="light"]) { --bg: #1a1a1a; ... } }
   :root[data-theme="dark"] { --bg: #1a1a1a; ... }
   Three-way toggle: auto → light → dark, saved to localStorage.

3. Typography: Use Inter or similar clean sans-serif (Google Fonts import). NOT monospace for body text. Monospace only for addresses/code. Strong size hierarchy — large headings, comfortable body.

4. No pure black (#000) or pure white (#fff) — use tinted neutrals.

5. Colors: Use Polkadot pink (#e6007a) as a subtle accent only, not as the dominant color. Most of the page should be neutral with accents used sparingly.

6. Layout: Clean grid, generous padding, clear visual sections. Cards with subtle borders, not heavy box-shadows. The page should feel like a well-designed fintech app, not a hackathon project.

7. Make it INTUITIVE — add clear explanatory text:
   - Brief explanation of what a bonding curve is (2-3 sentences)
   - Visual indicator of how the price curve works
   - Clear labels and helper text on all forms
   - Step-by-step guidance: "1. Connect wallet → 2. Create or select a token → 3. Buy/sell on the curve"

8. Mobile responsive — test at 375px width.

9. Respect prefers-reduced-motion for any animations.

10. Use :focus-visible for keyboard focus styles.

11. max-width: 65ch for prose text blocks.

12. Consistent spacing on 8px base grid.

After rewriting the HTML, run these slash commands in order:
- /polish (final quality pass on typography, spacing, color, motion)
- /audit (accessibility, performance, responsive check)
- /critique (UX design review)
Fix any issues found by each pass before moving to the next.

Then git commit with author "nicky <git@sus.cat>".

IMPORTANT: Preserve ALL contract ABIs, addresses, ethers.js logic, wallet connection code. Only change the HTML structure and CSS. You may restructure the HTML layout but the JS must remain functionally identical.'

while true; do
    echo "$(date): Starting rework agent" | tee -a "$LOG_FILE"
    cd "$PROJECT_DIR"
    claude --dangerously-skip-permissions -p "$PROMPT" --max-turns 200 2>&1 | tee -a "$LOG_FILE"
    
    cd "$PROJECT_DIR"
    if [ -n "$(git status --porcelain)" ]; then
        git add -A && git commit --author="nicky <git@sus.cat>" -m "Rework frontend: $(date '+%Y-%m-%d %H:%M')"
    fi
    
    echo "$(date): Waiting 2min before restart..." | tee -a "$LOG_FILE"
    sleep 120
done
