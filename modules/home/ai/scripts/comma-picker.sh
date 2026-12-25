# Picker for comma that never waits for input. comma sends it the matching
# packages, one `<attribute>.<output>` per line, and runs the one it prints

mapfile -t packages

# comma does not tell the picker which command it looks for, so take the first
# argument of comma that is not an option
mapfile -d '' -t args <"/proc/$PPID/cmdline"
command=
for ((i = 1; i < ${#args[@]}; i++)); do
  case "${args[i]}" in
    -P | --picker | -F | --nixpkgs-flake | --cache-level) i=$((i + 1)) ;;
    -*) ;;
    *)
      command="${args[i]}"
      break
      ;;
  esac
done

# Commands whose usual package has another name, and the shortest name is wrong
case "$command" in
  psql | pg_dump | pg_restore) preferred=postgresql ;;
  lsusb) preferred=usbutils ;;
  arp | ifconfig | netstat) preferred=net-tools ;;
  pdftoppm | pdftotext) preferred=poppler-utils ;;
  glxinfo) preferred=mesa-demos ;;
  htpasswd) preferred=apacheHttpd ;;
  *) preferred="$command" ;;
esac

choice="${packages[0]}"
for package in "${packages[@]}"; do
  if [ "${package%.*}" = "$preferred" ]; then
    choice="$package"
    break
  fi
  if [ "${#package}" -lt "${#choice}" ]; then
    choice="$package"
  fi
done

{
  echo "comma: automatically chose ${choice%.*} for '$command'. All variants:"
  for package in "${packages[@]}"; do
    echo "  ${package%.*}"
  done
  echo "To use another one, run \`nix shell nixpkgs#<package> -c $command\`"
} >&2
echo "$choice"
