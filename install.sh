#!/bin/sh

# For copy/paste
sudo apt install xclip
pip install pyright black isort

npm install -g typescript

# install treesitter CLI (nvim-treesitter `main` uses it to build parsers)
# build from source: the prebuilt npm binary needs a newer glibc than older ubuntu has
cargo install --locked tree-sitter-cli

# Install lua language server
mkdir lua-language-server && cd lua-language-server
curl -L -o lua-language-server.tar.gz https://github.com/LuaLS/lua-language-server/releases/download/3.15.0/lua-language-server-3.15.0-linux-x64.tar.gz
tar -xzf lua-language-server.tar.gz
cd ..
sudo mv lua-language-server /usr/local/bin/lua-language-server
echo "make sure /usr/local/bin/lua-language-server/bin/lua-language-server is on PATH"

# Install jsonls language server
npm i -g vscode-langservers-extracted

# markdown lsp
# curl -Lo ~/.local/bin/marksman https://github.com/artempyanykh/marksman/releases/latest/download/marksman-linux-x64
# chmod +x ~/.local/bin/marksman 


# TODO: install haskell and haskell-language-server

# purescript lsp
```
npm i -g purescript-language-server
```

# yaml lsp
npm install -g yaml-language-server


# wezterm (native linux): point it at the repo config. On Windows, copy/link wezterm/.wezterm.lua to %USERPROFILE%\.wezterm.lua
mkdir -p ~/.config/wezterm && ln -sf ~/.config/nvim/wezterm/.wezterm.lua ~/.config/wezterm/wezterm.lua
