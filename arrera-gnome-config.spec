Name:           arrera-gnome-config
Version:        2026.beta.1
Release:        11%{?dist}
Summary:        Default GNOME configuration and tweaks for Arrera Linux
License:        GPL-3.0-or-later
URL:            https://github.com/Arrera-Blue/arrera-gnome-config
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch

%description
Default GNOME desktop environment settings, window management preferences,
enabled extensions, Firefox policies, and dconf local database for Arrera Linux.

# ==============================================================================
# Edition: Home
# ==============================================================================
%package home
Summary:        Default GNOME configuration for Arrera Linux Home
RemovePathPostfixes: .home

Requires:       dconf
Requires:       gnome-shell
Requires:       gnome-shell-extension-appindicator
Requires:       gnome-shell-extension-forge
Requires:       gnome-shell-extension-gpaste
Requires:       gnome-shell-extension-background-logo
Requires:       gnome-shell-extension-desktop-icone
Requires:       gnome-shell-extension-arrera-desktop
Requires:       arrera-branding-home
Requires:       arrera-wallpapers

Provides:       %{name} = %{version}-%{release}
Conflicts:      %{name}-education
Conflicts:      %{name}-enterprise

%description home
Default GNOME desktop environment settings, window management preferences,
enabled extensions, Firefox policies, and dconf local database for Arrera Linux Home edition.

# ==============================================================================
# Edition: Education
# ==============================================================================
%package education
Summary:        Default GNOME configuration for Arrera Linux Education
RemovePathPostfixes: .education

Requires:       dconf
Requires:       gnome-shell
Requires:       gnome-shell-extension-appindicator
Requires:       gnome-shell-extension-forge
Requires:       gnome-shell-extension-gpaste
Requires:       gnome-shell-extension-background-logo
Requires:       gnome-shell-extension-desktop-icone
Requires:       gnome-shell-extension-arrera-desktop
Requires:       arrera-branding-education
Requires:       arrera-wallpapers

Provides:       %{name} = %{version}-%{release}
Conflicts:      %{name}-home
Conflicts:      %{name}-enterprise

%description education
Default GNOME desktop environment settings, window management preferences,
enabled extensions, Firefox policies, and dconf local database for Arrera Linux Education edition.

# ==============================================================================
# Edition: Enterprise
# ==============================================================================
%package enterprise
Summary:        Default GNOME configuration for Arrera Linux Enterprise
RemovePathPostfixes: .enterprise

Requires:       dconf
Requires:       gnome-shell
Requires:       gnome-shell-extension-appindicator
Requires:       gnome-shell-extension-forge
Requires:       gnome-shell-extension-gpaste
Requires:       gnome-shell-extension-background-logo
Requires:       gnome-shell-extension-desktop-icone
Requires:       gnome-shell-extension-arrera-desktop
Requires:       arrera-branding-enterprise
Requires:       arrera-wallpapers

Provides:       %{name} = %{version}-%{release}
Conflicts:      %{name}-home
Conflicts:      %{name}-education

%description enterprise
Default GNOME desktop environment settings, window management preferences,
enabled extensions, Firefox policies, and dconf local database for Arrera Linux Enterprise edition.

%prep
%autosetup

%build
# Aucune compilation binaire requise

%install
rm -rf %{buildroot}

mkdir -p %{buildroot}%{_sysconfdir}/dconf/db/local.d
mkdir -p %{buildroot}%{_sysconfdir}/firefox/policies

for edition in home education enterprise; do
    # 1. Base de règles dconf locales
    for f in src/${edition}/dconf/db/local.d/*; do
        if [ -f "$f" ]; then
            fname=$(basename "$f")
            cp "$f" "%{buildroot}%{_sysconfdir}/dconf/db/local.d/${fname}.${edition}"
        fi
    done

    # 2. Politique Firefox par défaut
    if [ -f "src/${edition}/firefox/policies.json" ]; then
        cp "src/${edition}/firefox/policies.json" "%{buildroot}%{_sysconfdir}/firefox/policies/policies.json.${edition}"
    fi
done

%post home
if [ -x /usr/bin/dconf ]; then
    /usr/bin/dconf update &>/dev/null || :
fi
if [ -f %{_sysconfdir}/firefox/policies/policies.json ]; then
    for dist_dir in /usr/lib64/firefox/distribution /usr/lib/firefox/distribution; do
        if [ -d "$dist_dir" ]; then
            cp -f %{_sysconfdir}/firefox/policies/policies.json "$dist_dir/policies.json" 2>/dev/null || :
        fi
    done
fi
for pref_file in /usr/lib64/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js /usr/lib/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js; do
    if [ -f "$pref_file" ]; then
        sed -i "s|^pref(\"browser.newtabpage.pinned\".*|pref(\"browser.newtabpage.pinned\",           '[]');|g" "$pref_file" 2>/dev/null || :
        sed -i 's|"https://start.fedoraproject.org/"|"about:home"|g' "$pref_file" 2>/dev/null || :
    fi
done

%transfiletriggerin home -- /usr/lib64/firefox /usr/lib/firefox
if [ -f %{_sysconfdir}/firefox/policies/policies.json ]; then
    for dist_dir in /usr/lib64/firefox/distribution /usr/lib/firefox/distribution; do
        if [ -d "$dist_dir" ]; then
            cp -f %{_sysconfdir}/firefox/policies/policies.json "$dist_dir/policies.json" 2>/dev/null || :
        fi
    done
fi
for pref_file in /usr/lib64/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js /usr/lib/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js; do
    if [ -f "$pref_file" ]; then
        sed -i "s|^pref(\"browser.newtabpage.pinned\".*|pref(\"browser.newtabpage.pinned\",           '[]');|g" "$pref_file" 2>/dev/null || :
        sed -i 's|"https://start.fedoraproject.org/"|"about:home"|g' "$pref_file" 2>/dev/null || :
    fi
done

%posttrans home
if [ -x /usr/bin/dconf ]; then
    /usr/bin/dconf update &>/dev/null || :
fi

%postun home
if [ -x /usr/bin/dconf ]; then
    /usr/bin/dconf update &>/dev/null || :
fi

%post education
if [ -x /usr/bin/dconf ]; then
    /usr/bin/dconf update &>/dev/null || :
fi
if [ -f %{_sysconfdir}/firefox/policies/policies.json ]; then
    for dist_dir in /usr/lib64/firefox/distribution /usr/lib/firefox/distribution; do
        if [ -d "$dist_dir" ]; then
            cp -f %{_sysconfdir}/firefox/policies/policies.json "$dist_dir/policies.json" 2>/dev/null || :
        fi
    done
fi
for pref_file in /usr/lib64/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js /usr/lib/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js; do
    if [ -f "$pref_file" ]; then
        sed -i "s|^pref(\"browser.newtabpage.pinned\".*|pref(\"browser.newtabpage.pinned\",           '[]');|g" "$pref_file" 2>/dev/null || :
        sed -i 's|"https://start.fedoraproject.org/"|"about:home"|g' "$pref_file" 2>/dev/null || :
    fi
done

%transfiletriggerin education -- /usr/lib64/firefox /usr/lib/firefox
if [ -f %{_sysconfdir}/firefox/policies/policies.json ]; then
    for dist_dir in /usr/lib64/firefox/distribution /usr/lib/firefox/distribution; do
        if [ -d "$dist_dir" ]; then
            cp -f %{_sysconfdir}/firefox/policies/policies.json "$dist_dir/policies.json" 2>/dev/null || :
        fi
    done
fi
for pref_file in /usr/lib64/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js /usr/lib/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js; do
    if [ -f "$pref_file" ]; then
        sed -i "s|^pref(\"browser.newtabpage.pinned\".*|pref(\"browser.newtabpage.pinned\",           '[]');|g" "$pref_file" 2>/dev/null || :
        sed -i 's|"https://start.fedoraproject.org/"|"about:home"|g' "$pref_file" 2>/dev/null || :
    fi
done

%posttrans education
if [ -x /usr/bin/dconf ]; then
    /usr/bin/dconf update &>/dev/null || :
fi

%postun education
if [ -x /usr/bin/dconf ]; then
    /usr/bin/dconf update &>/dev/null || :
fi

%post enterprise
if [ -x /usr/bin/dconf ]; then
    /usr/bin/dconf update &>/dev/null || :
fi
if [ -f %{_sysconfdir}/firefox/policies/policies.json ]; then
    for dist_dir in /usr/lib64/firefox/distribution /usr/lib/firefox/distribution; do
        if [ -d "$dist_dir" ]; then
            cp -f %{_sysconfdir}/firefox/policies/policies.json "$dist_dir/policies.json" 2>/dev/null || :
        fi
    done
fi
for pref_file in /usr/lib64/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js /usr/lib/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js; do
    if [ -f "$pref_file" ]; then
        sed -i "s|^pref(\"browser.newtabpage.pinned\".*|pref(\"browser.newtabpage.pinned\",           '[]');|g" "$pref_file" 2>/dev/null || :
        sed -i 's|"https://start.fedoraproject.org/"|"about:home"|g' "$pref_file" 2>/dev/null || :
    fi
done

%transfiletriggerin enterprise -- /usr/lib64/firefox /usr/lib/firefox
if [ -f %{_sysconfdir}/firefox/policies/policies.json ]; then
    for dist_dir in /usr/lib64/firefox/distribution /usr/lib/firefox/distribution; do
        if [ -d "$dist_dir" ]; then
            cp -f %{_sysconfdir}/firefox/policies/policies.json "$dist_dir/policies.json" 2>/dev/null || :
        fi
    done
fi
for pref_file in /usr/lib64/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js /usr/lib/firefox/browser/defaults/preferences/firefox-redhat-default-prefs.js; do
    if [ -f "$pref_file" ]; then
        sed -i "s|^pref(\"browser.newtabpage.pinned\".*|pref(\"browser.newtabpage.pinned\",           '[]');|g" "$pref_file" 2>/dev/null || :
        sed -i 's|"https://start.fedoraproject.org/"|"about:home"|g' "$pref_file" 2>/dev/null || :
    fi
done

%posttrans enterprise
if [ -x /usr/bin/dconf ]; then
    /usr/bin/dconf update &>/dev/null || :
fi

%postun enterprise
if [ -x /usr/bin/dconf ]; then
    /usr/bin/dconf update &>/dev/null || :
fi

# ==============================================================================
# Files
# ==============================================================================
%files home
%license LICENSE
%config %{_sysconfdir}/dconf/db/local.d/*.home
%config %{_sysconfdir}/firefox/policies/policies.json.home

%files education
%license LICENSE
%config %{_sysconfdir}/dconf/db/local.d/*.education
%config %{_sysconfdir}/firefox/policies/policies.json.education

%files enterprise
%license LICENSE
%config %{_sysconfdir}/dconf/db/local.d/*.enterprise
%config %{_sysconfdir}/firefox/policies/policies.json.enterprise

%changelog
* Sat Dec 05 2026 Arrera Software <contact@arrera.org> - 2026.beta.1-9
- Set boulogne_sur_mer3.jpg as the default desktop and screensaver wallpaper for Home and Education editions
- Set moon3.jpg as the default desktop and screensaver wallpaper for Enterprise edition
- Update Arrera Desktop dconf settings (05-flavor) across all editions (Home, Education, Enterprise)
- Add gnome-shell-extension-desktop-icone dependency across all editions
- Enable background-logo@fedorahosted.org by default on Enterprise edition only (keep installed on Home and Education)
- Remove forge@jmmaranan.com from 01-extensions (now managed dynamically by arrera-desktop via enable-forge)

* Sun Nov 15 2026 Arrera Software <contact@arrera.org> - 2026.beta.1-8
- Fix extension UUID in 01-extensions (arrera-desktop@linux.arrera-software.fr) so Arrera Desktop is enabled by default on fresh installs
- Run dconf update in %posttrans to ensure local dconf database is compiled at the end of OS installation transactions
* Sat Nov 14 2026 Arrera Software <contact@arrera.org> - 2026.beta.1-7
- Replace gnome-shell-extension-arrera-dock, gnome-shell-extension-arrera-top-bar, and gnome-shell-extension-arrera-app-menu with gnome-shell-extension-arrera-desktop
- Update default desktop flavor and enabled extensions for Arrera Desktop
- Prevent Fedora start page from reappearing in Firefox after updates via policies.json and RPM file triggers

* Sun Nov 08 2026 Arrera Software <contact@arrera.org> - 2026.beta.1-6
- Update default desktop flavors for Home, Enterprise, and Education editions
- Remove switch_flavor utility and related symlinks

* Fri Oct 09 2026 Arrera Software <contact@arrera.org> - 2026.beta.1-5
- Add switch_flavor command in /usr/bin with aliases (switch-flavor, arrera-switch-flavor)
- Require gnome-shell-extension-arrera-top-bar and gnome-shell-extension-arrera-app-menu across all editions
- Set default desktop flavor: Flavor 2 (Modern desktop) for Home and Enterprise, Flavor 1 (Windows/ChromeOS) for Education

* Thu Oct 01 2026 Arrera Software <contact@arrera.org> - 2026.beta.1-4
- Configure edition-specific background logos from arrera-branding
- Explicitly require arrera-branding-<edition> for each package

* Thu Oct 01 2026 Arrera Software <contact@arrera.org> - 2026.beta.1-3
- Split package into 3 edition subpackages: home, education, enterprise

* Sat Sep 19 2026 Arrera Software <contact@arrera.org> - 2026.beta.1-2
- Add clean default Firefox policy in /etc/firefox/policies/policies.json

* Sun Sep 06 2026 Arrera Software <contact@arrera.org> - 1.0.2-1
- Add gnome-shell-extension-arrera-dock to default enabled extensions

* Thu Aug 27 2026 Arrera Software <contact@arrera.org> - 1.0.1-1
- Remove /etc/dconf/profile/user to prevent file conflict with standard dconf package
