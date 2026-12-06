case ":$PATH:" in
*":$DEV_SHIMS:"*) ;;
*) PATH="$DEV_SHIMS:/opt/dev/bin:/nix/var/nix/profiles/default/bin:$PATH" ;;
esac
