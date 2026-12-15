Name:           count-files
Version:        1.0
Release:        1%{?dist}
Summary:        Bash script for counting files in Linux
License:        MIT
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch
Requires:       /bin/bash

%description
A Bash script for counting regular files, directories,
symbolic links and calculating total file size.

%prep
%setup -q

%build
# No compilation required

%install
mkdir -p %{buildroot}/usr/bin
install -m 755 count_files.sh %{buildroot}/usr/bin/count-files

%files
/usr/bin/count-files

%changelog
* Tue Dec 15 2026 Viacheslav Baliura - 1.0-1
- Initial RPM package
