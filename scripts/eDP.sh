#!/usr/bin/env bash

grep "disabled = true," $HOME/.config/hypr/configs/displays.lua
Status=$?

if [[ $Status -eq 0 ]]; then
    sed -i '/disabled = true,/d' $HOME/.config/hypr/configs/displays.lua
else
    sed -i '/output = "eDP-1",/a \ \tdisabled = true,' $HOME/.config/hypr/configs/displays.lua
fi
