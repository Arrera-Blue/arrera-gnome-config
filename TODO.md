# TODO : `arrera-gnome-config`

Relecture du 14/12/2026. 🟠 important · 🟡 qualité.

**Vérifié, rien à faire :** toutes les clés `arrera-desktop` des fichiers `05-flavor` existent dans le schéma de l'extension.

## 🟠 Important
- [ ] `LICENSE` ne contient pas le texte de la licence (« standard GPL-3.0 license text »). Mettre le texte complet.
- [ ] Le paquet modifie avec `sed` un fichier appartenant à Firefox : annulé à chaque mise à jour de Firefox. Utiliser `/etc/firefox/policies/policies.json` ou un fichier de préférences séparé.
- [ ] `01-extensions` active `gpaste-reloaded@feuerfuchs.eu`, sans doute obsolète. Vérifier puis retirer.

## 🟡 Qualité
- [ ] `src/*/dconf/profile/user` n'est jamais installé : l'installer ou le supprimer.
- [ ] Home, Education et Enterprise sont presque identiques : une base commune et un petit fichier par édition.
- [ ] Les scripts RPM sont recopiés 3 fois : utiliser une macro.
- [ ] `Release: 11`, mais le changelog s'arrête à -9.
- [ ] Ajouter un README : quel fichier règle quoi, et comment tester.
- [ ] CI : `dconf compile` sur chaque édition et contrôle des clés par rapport aux schémas.
