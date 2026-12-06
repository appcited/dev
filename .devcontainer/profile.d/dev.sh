case ":$PATH:" in
*:/opt/dev/shims:*) ;;
*) PATH="/opt/dev/shims:/opt/dev/bin:/nix/var/nix/profiles/default/bin:$PATH" ;;
esac
