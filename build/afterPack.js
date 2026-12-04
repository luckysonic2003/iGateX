'use strict';
// Mac のインストーラーを作る途中で、アプリに「簡易署名（ad-hoc）」を付けます。
// 署名がまったくないアプリは、Apple Silicon の Mac で「壊れているため開けません」と出ます。
// 簡易署名があれば、「開発元を確認できません」の警告になり、「このまま開く」で開けます。
const { execFileSync } = require('child_process');
const path = require('path');

exports.default = async function afterPack(context) {
  if (context.electronPlatformName !== 'darwin') return;
  const app = path.join(context.appOutDir, `${context.packager.appInfo.productFilename}.app`);
  console.log(`  • 簡易署名を付けます: ${app}`);
  execFileSync('codesign', ['--force', '--deep', '--sign', '-', app], { stdio: 'inherit' });
  execFileSync('codesign', ['--verify', '--deep', '--strict', app], { stdio: 'inherit' }); // 付いていなければ、ここで止めます
  console.log('  • 簡易署名を確認しました');
};
