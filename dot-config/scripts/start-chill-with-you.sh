#!/usr/bin/env bash

# Esperar a que Hyprland y Steam estén listos
sleep 5
hyprpm reload
# Lanzar Chill With You
steam -silent -applaunch 3548580
