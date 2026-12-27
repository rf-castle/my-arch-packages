#!/bin/bash
# sway-tabs-render-hidden.sh

# スクリプトをエラーで停止させる
set -e

# patchのコピー
cp "$(dirname "$0")/tabs-render-hidden.patch" $PACKAGE_PATH
cp "$(dirname "$0")/text-input-multi.patch" $PACKAGE_PATH
cp "$(dirname "$0")/kde-output-order.patch" $PACKAGE_PATH
cp "$(dirname "$0")/kde-plasma-shell.patch" $PACKAGE_PATH
cp "$(dirname "$0")/kde-window-management.patch" $PACKAGE_PATH
cp "$(dirname "$0")/kde-virtual-desktop.patch" $PACKAGE_PATH
cp "$(dirname "$0")/background-hidden-frames.patch" $PACKAGE_PATH
cp "$(dirname "$0")/layer-shell-on-demand-focus.patch" $PACKAGE_PATH
cp "$(dirname "$0")/kde-dpms.patch" $PACKAGE_PATH
cp "$(dirname "$0")/kde-screen-edge.patch" $PACKAGE_PATH

# タグ署名(?signed)を検証するための鍵をbuilderに取り込む
sudo -u builder gpg --import "$PACKAGE_PATH"/keys/pgp/*.asc

# PKGBUILDを編集する
pushd $PACKAGE_PATH

# 置換が空振りしたら止める(公式側のPKGBUILDが変わったとき、素のswayをビルドしないため)
check() {
  grep -qF -- "$1" PKGBUILD || { echo "PKGBUILDの書き換えに失敗: $1"; exit 1; }
}

# パッケージ名を変え、元の名前は_pkgnameに残す
sed -i 's/^pkgname=sway$/pkgname=sway-tabs-render-hidden\n_pkgname=sway/' PKGBUILD
check '_pkgname=sway'
sed -i "s/^pkgdesc=.*/pkgdesc='Tiling Wayland compositor (with tabs_render_hidden and tabs_opacity: draw hidden tabs under translucent windows with per-tab opacity)'/" PKGBUILD
check 'tabs_render_hidden'

# 公式のswayと入れ替えられるようにする
sed -i "s/^provides=('wayland-compositor')$/provides=(\"sway=\$epoch:\$pkgver\" 'wayland-compositor')\nconflicts=('sway')/" PKGBUILD
check "conflicts=('sway')"

# ソースの展開先を$_pkgnameにする
sed -i 's|"git+https://github.com/swaywm/sway.git|"$_pkgname::git+https://github.com/swaywm/sway.git|' PKGBUILD
check '"$_pkgname::git+'

# source行・sha512sums行
# 複数行に渡るため、perlを使って行を追加
perl -0777 -i -pe '
  s/(^source=\([\s\S]*?)(\))/\1\n        "tabs-render-hidden.patch"\n        "text-input-multi.patch"\n        "kde-output-order.patch"\n        "kde-plasma-shell.patch"\n        "kde-window-management.patch"\n        "kde-virtual-desktop.patch"\n        "background-hidden-frames.patch"\n        "layer-shell-on-demand-focus.patch"\n        "kde-dpms.patch"\n        "kde-screen-edge.patch"\2/m
' PKGBUILD
check '"tabs-render-hidden.patch"'
check '"text-input-multi.patch"'
check '"kde-output-order.patch"'
check '"kde-plasma-shell.patch"'
check '"kde-window-management.patch"'
check '"kde-virtual-desktop.patch"'
check '"background-hidden-frames.patch"'
check '"layer-shell-on-demand-focus.patch"'
check '"kde-dpms.patch"'
check '"kde-screen-edge.patch"'
perl -0777 -i -pe '
  s/(^sha512sums=\([\s\S]*?)(\))/\1\n            '\''0412dd0f61e4d121349103c6469e1314075f26a906e8bdfbf4974c4090d7906cb9434e8db308bb9304dc5e9b13a6bff181096cafd3b365effe61583b84dd7909'\''\n            '\''7350a20c34b81067d31dab8001e170ca8f22dd5ad6425a304498e220142c30babd396579856e900503875f9ea465d6353f8dcceb291489a9ceeac71b1f03e355'\''\n            '\''648dcbf68524e6200bf1d31e74becc2bc558f951137b7fef1d397f3b06c17ce8c180ab7210931a9ee5e5b000cc5eddcefd4171be2888544a62a8fd29f6c166fd'\''\n            '\''e238537de5226ebf40d4c3018ff3902cbee2a952394ff51c6a07e46a0cec80af26ad309d91059e2d5772f8b6c73d8866891201fef5814e5f4fdc986cefbfa7c8'\''\n            '\''edcb67bfe736b1df941ff5b2306a6b8201ea6a6bd6917b939987e2a91eed667cf8921e421ac9eaff0f19ac3bb36b6563ce08e7ccac97a55dd2f3ff0025492e61'\''\n            '\''492fb6ac7af86e4ce9822a1a2cfc1272b22eb6e662fe1c10e7506043e4dd355fc6d36ba1f3b515a7ce4b52d6d563b3d4f47f5f36a34d6658d37b4d74642a2a86'\''\n            '\''7730897597a578c28c24688c109388a4d730325823aa053803296f36878f0e4fd6e75a564cb5d72b18f7eef07c809a0e923acbf376d7258e8faa26d13d84a938'\''\n            '\''c901dfa9df4d1b9de44701526347387a175a65dbce75ba5e55e078ac6d33a7283352d0c1024bd835938a0b4e2b67972af18f5f87952672c1d167a59a252999b5'\''\n            '\''46543b73ab4ae10a2dbb75e2c8f7934142de64d3f5f3c920085886dcd95375ebdabfde47fcc6d6b577a2cbf3e7cd5a4c16c3953b8787aa552a107423ebf1a7a0'\''\n            '\''d7ed4eb5b15406a873940540ffec04b511af1f922f016734092dfe46ea68a46ea5fa4aa58f1d617d50d67e63cb2619b6f72f6b6067abdfe9de4fdf49b48f9ed8'\''\2/m
' PKGBUILD
check '0412dd0f61e4d121'
check '7350a20c34b81067'
check '648dcbf68524e620'
check 'e238537de5226ebf'
check 'edcb67bfe736b1df'
check '492fb6ac7af86e4c'
check '7730897597a578c2'
check 'c901dfa9df4d1b9d'
check '46543b73ab4ae10a'
check 'd7ed4eb5b15406a8'

# ソースディレクトリの参照を$_pkgnameにする(ライセンスのインストール先は$pkgnameのまま)
sed -i -e 's|cd "\$pkgname"|cd "$_pkgname"|' \
       -e 's|arch-meson build "\$pkgname"|arch-meson build "$_pkgname"|' \
       -e 's|"\$pkgname/LICENSE"|"$_pkgname/LICENSE"|' PKGBUILD
check 'cd "$_pkgname"'
check 'arch-meson build "$_pkgname"'
check '"$_pkgname/LICENSE"'

# prepare()でパッチを当てる
# text-input-multi.patch: 同じクライアントが複数のtext-inputを持つとき(JetBrains IDEの複数ウィンドウなど)、
# IMEの確定文字列が無効なtext-inputに送られたり、片方のdisableでIMEが止まったりするのを直す。
# また、disableを送らずにフォーカスを失ったクライアント(JetBrains Runtime)が戻ってきたとき、IMEをactivateし直す
# kde-output-order.patch: kde_output_order_v1を実装する。Plasma 6.8以降のplasmashellは、
# これで画面の一覧を受け取るまでパネルも壁紙も出さない
# kde-plasma-shell.patch: org_kde_plasma_shellを実装する。plasmashellのポップアップ、通知、OSD、ツールチップを、
# タイルに入れずにplasmashellの指定した位置へ出す。for_windowと配置デーモンはいらなくなる
# kde-window-management.patch: org_kde_plasma_window_managementを実装する。Plasmaのタスクマネージャーに
# ウィンドウの一覧が出て、切り替えや全画面化などの操作ができる
# kde-virtual-desktop.patch: org_kde_plasma_virtual_desktop_managementを実装する。
# ワークスペースが仮想デスクトップとしてPlasmaのページャーに出て、切り替えやウィンドウの移動ができる
# background-hidden-frames.patch: ウィンドウで隠れた壁紙にもframe callbackを返す。
# これがないと、画面が隠れた状態で起動したplasmashellがパネルを出さないことがある
# layer-shell-on-demand-focus.patch: 上流のcff7a88bdaと33ae5a92d5(1.12より後)。フォーカスをon-demandで受け取る
# layer-shellの表示(KRunnerなど)が、表示直後にフォーカスを失い、文字が後ろのウィンドウに入るのを直す
# kde-dpms.patch: org_kde_kwin_dpmsを実装する。Plasmaの「電源管理」で設定した時間に画面が消える。
# これで消した画面は、キーやマウスの入力で点け直す(PowerDevilは消すだけで、点けるのはコンポジターの役目)
# kde-screen-edge.patch: kde_screen_edge_v1を実装する。Plasmaのパネルの「自動的に隠す」と
# 「ウィンドウを避ける」が動き、画面の端にポインターを当てるとパネルが出る
sed -i 's|^\(  patch -Np1 -i "\$srcdir/remove_git_version_format.patch"\)$|&\n  patch -Np1 -i "$srcdir/tabs-render-hidden.patch"\n  patch -Np1 -i "$srcdir/text-input-multi.patch"\n  patch -Np1 -i "$srcdir/kde-output-order.patch"\n  patch -Np1 -i "$srcdir/kde-plasma-shell.patch"\n  patch -Np1 -i "$srcdir/kde-window-management.patch"\n  patch -Np1 -i "$srcdir/kde-virtual-desktop.patch"\n  patch -Np1 -i "$srcdir/background-hidden-frames.patch"\n  patch -Np1 -i "$srcdir/layer-shell-on-demand-focus.patch"\n  patch -Np1 -i "$srcdir/kde-dpms.patch"\n  patch -Np1 -i "$srcdir/kde-screen-edge.patch"|' PKGBUILD
check 'patch -Np1 -i "$srcdir/tabs-render-hidden.patch"'
check 'patch -Np1 -i "$srcdir/text-input-multi.patch"'
check 'patch -Np1 -i "$srcdir/kde-output-order.patch"'
check 'patch -Np1 -i "$srcdir/kde-plasma-shell.patch"'
check 'patch -Np1 -i "$srcdir/kde-window-management.patch"'
check 'patch -Np1 -i "$srcdir/kde-virtual-desktop.patch"'
check 'patch -Np1 -i "$srcdir/background-hidden-frames.patch"'
check 'patch -Np1 -i "$srcdir/layer-shell-on-demand-focus.patch"'
check 'patch -Np1 -i "$srcdir/kde-dpms.patch"'
check 'patch -Np1 -i "$srcdir/kde-screen-edge.patch"'

popd
