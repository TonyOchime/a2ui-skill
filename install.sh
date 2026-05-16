#!/usr/bin/env bash
# A2UI Skill Installer
# Installs the a2ui-guide skill for Gemini CLI and/or Cline
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="a2ui-guide"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}🎨 A2UI Skill Installer${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

installed=0

# --- Gemini CLI ---
GEMINI_SKILLS_DIR="$HOME/.gemini/skills"
if [ -d "$HOME/.gemini" ]; then
    echo -e "${BLUE}📦 Gemini CLI detected${NC}"
    TARGET="$GEMINI_SKILLS_DIR/$SKILL_NAME"

    if [ -d "$TARGET" ]; then
        echo -e "   ${YELLOW}⚠  Existing installation found. Updating...${NC}"
        rm -rf "$TARGET"
    fi

    mkdir -p "$GEMINI_SKILLS_DIR"
    cp -R "$SCRIPT_DIR/SKILL.md" "$SCRIPT_DIR/references" "$TARGET/" 2>/dev/null || {
        mkdir -p "$TARGET"
        cp "$SCRIPT_DIR/SKILL.md" "$TARGET/"
        cp -R "$SCRIPT_DIR/references" "$TARGET/"
    }

    echo -e "   ${GREEN}✅ Installed to $TARGET${NC}"
    installed=$((installed + 1))
else
    echo -e "   ${YELLOW}⏭  Gemini CLI not found (~/.gemini/ does not exist). Skipping.${NC}"
fi

echo ""

# --- Cline ---
CLINE_SKILLS_DIR="$HOME/.agents/skills"
if [ -d "$HOME/.agents" ]; then
    echo -e "${BLUE}📦 Cline detected${NC}"
    TARGET="$CLINE_SKILLS_DIR/$SKILL_NAME"

    if [ -d "$TARGET" ]; then
        echo -e "   ${YELLOW}⚠  Existing installation found. Updating...${NC}"
        rm -rf "$TARGET"
    fi

    mkdir -p "$CLINE_SKILLS_DIR"
    cp -R "$SCRIPT_DIR/SKILL.md" "$SCRIPT_DIR/references" "$TARGET/" 2>/dev/null || {
        mkdir -p "$TARGET"
        cp "$SCRIPT_DIR/SKILL.md" "$TARGET/"
        cp -R "$SCRIPT_DIR/references" "$TARGET/"
    }

    echo -e "   ${GREEN}✅ Installed to $TARGET${NC}"
    installed=$((installed + 1))
else
    echo -e "   ${YELLOW}⏭  Cline not found (~/.agents/ does not exist). Skipping.${NC}"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

if [ $installed -eq 0 ]; then
    echo -e "${YELLOW}No supported AI tools detected.${NC}"
    echo ""
    echo "Manual installation:"
    echo "  Gemini CLI:  mkdir -p ~/.gemini/skills/$SKILL_NAME && cp -R SKILL.md references ~/.gemini/skills/$SKILL_NAME/"
    echo "  Cline:       mkdir -p ~/.agents/skills/$SKILL_NAME && cp -R SKILL.md references ~/.agents/skills/$SKILL_NAME/"
else
    echo -e "${GREEN}✅ Installed to $installed tool(s). The skill is ready to use!${NC}"
fi
