function yadm --wraps yadm --description 'yadm enter の間だけ ~/.git に gitdir: を書き、~/.jj を置く'
  if test "$argv[1]" != enter
    command yadm $argv
    return
  end

  set -l repo (command yadm introspect repo 2>/dev/null)
  if test -z "$repo"
    command yadm $argv
    return
  end

  set -l dotgit ~/.git
  set -l dotjj ~/.jj
  # jj の本体は yadm の repo の隣 (repo.git と同じ場所の repo.jj) に置き、enter の間だけ ~/.jj に移す
  set -l jjrepo (path dirname $repo)/repo.jj
  set -l made_git 0
  set -l made_jj 0

  # 既存の ~/.git と ~/.jj は自分で作ったものではないので、書き換えも削除もしない
  if not test -e $dotgit; and not test -L $dotgit
    echo "gitdir: $repo" >$dotgit
    set made_git 1
  end
  if test -d $jjrepo; and not test -e $dotjj; and not test -L $dotjj
    if command mv $jjrepo $dotjj
      set made_jj 1
    end
  end

  command yadm $argv
  set -l code $status
  # シェル終了後（Ctrl-C などで抜けた場合も含む）に必ず片付ける
  if test $made_git = 1
    command rm -f $dotgit
  end
  if test $made_jj = 1
    command mv $dotjj $jjrepo
  end
  return $code
end
