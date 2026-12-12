# Kerberos

Lo script non gestisce l'autenticazione. Prima di lanciarlo:

- l'utente che esegue `sudo -u hdfs` deve avere un ticket valido per il principal `hdfs/<fqdn>@<REALM>`;
- verificare con `sudo -u hdfs klist`;
- il keytab non va versionato (vedi `.gitignore`).
