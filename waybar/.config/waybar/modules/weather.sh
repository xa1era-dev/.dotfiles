#!/usr/bin/env bash
set -euo pipefail
weather=$(curl -s 'https://wttr.in/Ekaterinburg?format=\{"text":"🌡️+%t",+"tooltip":"%c+%C\rОщущается+как:+%f\rВетер:+%w"\}&lang=ru')
printf "$weather\n"
