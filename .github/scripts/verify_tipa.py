import hashlib
import pathlib
import plistlib
import subprocess
import zipfile

packages = list(pathlib.Path('Application').glob('*.tipa'))
assert len(packages) == 1, packages
package = packages[0]
with zipfile.ZipFile(package) as archive:
    assert archive.testzip() is None
    info = plistlib.loads(archive.read('Payload/Dopamine.app/Info.plist'))
    binary = archive.read('Payload/Dopamine.app/' + info['CFBundleExecutable'])
    assert binary[:4] in (b'\xcf\xfa\xed\xfe', b'\xca\xfe\xba\xbe', b'\xbe\xba\xfe\xca')
    assert any(name.endswith('/basebin.tar') for name in archive.namelist())
    assert 'Payload/Dopamine.app/roothideapp.deb' in archive.namelist()
    mode = archive.getinfo('Payload/Dopamine.app/' + info['CFBundleExecutable']).external_attr >> 16
    assert mode & 0o111, 'App executable permission missing'
    print('Bundle:', info['CFBundleIdentifier'])
    print('Version:', info['CFBundleShortVersionString'])
print('Package:', package)
print('SHA256:', hashlib.sha256(package.read_bytes()).hexdigest())
executable = pathlib.Path('Application/build/Build/Products/Debug-iphoneos/Dopamine.app') / info['CFBundleExecutable']
entitlements = plistlib.loads(subprocess.check_output(['ldid', '-e', str(executable)]))
assert entitlements.get('platform-application') is True
assert entitlements.get('com.apple.private.security.no-sandbox') is True
print('Required app entitlements verified')
