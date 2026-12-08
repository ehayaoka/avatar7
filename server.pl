#!/usr/bin/perl
# このフォルダの中身を http://127.0.0.1:<port>/ で配るだけの小さなサーバー（Mac に標準で入っている perl で動く）
use strict; use warnings;
use IO::Socket::INET; use File::Basename qw(dirname); use Cwd qw(abs_path);
my $port = $ARGV[0] || 8765;
my $root = dirname(abs_path($0));
my %mime = (html => 'text/html; charset=utf-8', js => 'text/javascript; charset=utf-8', css => 'text/css; charset=utf-8',
            json => 'application/json; charset=utf-8', png => 'image/png', jpg => 'image/jpeg', jpeg => 'image/jpeg',
            svg => 'image/svg+xml', txt => 'text/plain; charset=utf-8', ico => 'image/x-icon', wav => 'audio/wav');
my $srv = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => $port, Proto => 'tcp', Listen => 64, ReuseAddr => 1)
  or die "ポート $port を開けません: $!\n";
$SIG{CHLD} = 'IGNORE'; $SIG{PIPE} = 'IGNORE';
print "http://127.0.0.1:$port/ で待機中（終了するにはこのウィンドウを閉じる）\n";
while (1) {
  my $c = $srv->accept or next;
  my $pid = fork;
  if (!defined $pid) { close $c; next; }
  if ($pid) { close $c; next; }
  close $srv; alarm 20;                       # 子プロセス：1リクエストだけ処理して終了
  my $req = <$c>; exit 0 unless defined $req;
  while (defined(my $l = <$c>)) { last if $l =~ /^\r?\n$/; }
  my ($method, $path) = $req =~ m{^(GET|HEAD) (\S+)};
  sub reply { my ($c, $code, $msg) = @_; print $c "HTTP/1.1 $code\r\nContent-Type: text/plain; charset=utf-8\r\nContent-Length: " . length($msg) . "\r\nConnection: close\r\n\r\n$msg"; close $c; exit 0; }
  reply($c, '405 Method Not Allowed', 'method not allowed') unless $method;
  $path =~ s/[?#].*$//; $path =~ s/%([0-9A-Fa-f]{2})/chr(hex($1))/ge;
  $path = '/index.html' if $path eq '/';
  reply($c, '403 Forbidden', 'forbidden') if $path =~ m{\.\.} || $path !~ m{^/};
  my $file = $root . $path;
  reply($c, '404 Not Found', 'not found') unless -f $file;
  my ($ext) = $file =~ /\.([A-Za-z0-9]+)$/;
  my $type = $mime{lc($ext || '')} || 'application/octet-stream';
  open(my $fh, '<:raw', $file) or reply($c, '404 Not Found', 'not found');
  my $size = -s $file;
  print $c "HTTP/1.1 200 OK\r\nContent-Type: $type\r\nContent-Length: $size\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n";
  if ($method eq 'GET') { my $buf; while (read($fh, $buf, 65536)) { print $c $buf; } }
  close $fh; close $c; exit 0;
}
