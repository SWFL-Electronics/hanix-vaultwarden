# Vaultwarden HaNix application

This repository packages Vaultwarden as an independent registry application.
The service keeps its encrypted SQLite database, attachments and sends under
the declared ZFS-backed fleet path. Users authenticate directly with
Vaultwarden; the app has no Authentik or forward-auth dependency.

HaNix owns `vaultwarden.service`, and Caddy publishes its private HTTP listener
through the Keepalived VIP. Public signups and invitations are disabled for the
isolated migration instance while existing accounts and client sync remain
available.
