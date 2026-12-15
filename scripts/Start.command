#!/bin/zsh -f
set -eu
umask 077
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
unset PERL5OPT PERL5LIB PERLLIB
cd -- "${0:A:h}"
[[ -x /usr/bin/perl && -f install.pl && ! -L install.pl ]] || {
  print -ru2 '缺少系统 Perl 或安装文件，未安装。Missing Perl or installer.'
  exit 1
}
exec /usr/bin/perl ./install.pl --interactive
