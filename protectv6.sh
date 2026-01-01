#!/bin/bash

REMOTE_PATH="/var/www/pterodactyl/app/Http/Controllers/Admin/Settings/IndexController.php"
TIMESTAMP=$(date -u +"%Y-%m-%d-%H-%M-%S")
BACKUP_PATH="${REMOTE_PATH}.bak_${TIMESTAMP}"

echo "🚀 Memasang proteksi Anti Akses Settings..."

if [ -f "$REMOTE_PATH" ]; then
  mv "$REMOTE_PATH" "$BACKUP_PATH"
  echo "📦 Backup file lama dibuat di $BACKUP_PATH"
fi

mkdir -p "$(dirname "$REMOTE_PATH")"
chmod 755 "$(dirname "$REMOTE_PATH")"

cat > "$REMOTE_PATH" << 'EOF'
<?php

namespace Pterodactyl\Http\Controllers\Admin\Settings;

use Illuminate\View\View;
use Illuminate\Http\RedirectResponse;
use Illuminate\Support\Facades\Auth;
use Prologue\Alerts\AlertsMessageBag;
use Illuminate\Contracts\Console\Kernel;
use Illuminate\View\Factory as ViewFactory;
use Pterodactyl\Http\Controllers\Controller;
use Pterodactyl\Traits\Helpers\AvailableLanguages;
use Pterodactyl\Services\Helpers\SoftwareVersionService;
use Pterodactyl\Contracts\Repository\SettingsRepositoryInterface;
use Pterodactyl\Http\Requests\Admin\Settings\BaseSettingsFormRequest;

class IndexController extends Controller
{
    use AvailableLanguages;

    public function __construct(
        private AlertsMessageBag $alert,
        private Kernel $kernel,
        private SettingsRepositoryInterface $settings,
        private SoftwareVersionService $versionService,
        private ViewFactory $view
    ) {
    }

    public function index(): View
    {
        $user = Auth::user();
        if (!$user || $user->id !== 1) {
            abort(403, '𝙰𝙽𝙶𝙺𝙰𝚂𝙰 𝙿𝚁𝙾𝚃𝙴𝙲𝚃 𝙰𝙽𝚃𝙸 𝚅𝙸𝙴𝚆 𝙼𝙴𝙽𝚄 𝚂𝙴𝚃𝚃𝙸𝙽𝙶𝚂 𝙰𝙲𝚃𝙸𝚅𝙴 - 𝙰𝙺𝚂𝙴𝚂 𝙳𝙸𝚃𝙾𝙻𝙰𝙺');
        }

        return $this->view->make('admin.settings.index', [
            'version' => $this->versionService,
            'languages' => $this->getAvailableLanguages(true),
        ]);
    }

    public function update(BaseSettingsFormRequest $request): RedirectResponse
    {
        $user = Auth::user();
        if (!$user || $user->id !== 1) {
            abort(403, '𝙰𝙽𝙶𝙺𝙰𝚂𝙰 𝙿𝚁𝙾𝚃𝙴𝙲𝚃 𝙰𝙽𝚃𝙸 𝚅𝙸𝙴𝚆 𝙼𝙴𝙽𝚄 𝚂𝙴𝚃𝚃𝙸𝙽𝙶𝚂 𝙰𝙲𝚃𝙸𝚅𝙴 - 𝙰𝙺𝚂𝙴𝚂 𝙳𝙸𝚃𝙾𝙻𝙰𝙺');
        }

        foreach ($request->normalize() as $key => $value) {
            $this->settings->set('settings::' . $key, $value);
        }

        $this->kernel->call('queue:restart');
        $this->alert->success(
            '𝙿𝙰𝙽𝙴𝙻 𝚂𝙴𝚃𝚃𝙸𝙽𝙶𝚂 𝙷𝙰𝚅𝙴 𝙱𝙴𝙴𝙽 𝚄𝙿𝙳𝙰𝚃𝙴𝙳 𝚂𝚄𝙲𝙲𝙴𝚂𝚂𝙵𝚄𝙻𝙻𝚈 𝙰𝙽𝙳 𝚃𝙷𝙴 𝚀𝚄𝙴𝚄𝙴 𝚆𝙾𝚁𝙺𝙴𝚁 𝚆𝙰𝚂 𝚁𝙴𝚂𝚃𝙰𝚁𝚃𝙴𝙳 𝚃𝙾 𝙰𝙿𝙿𝙻𝚈 𝚃𝙷𝙴𝚂𝙴 𝙲𝙷𝙰𝙽𝙶𝙴𝚂.'
        )->flash();

        return redirect()->route('admin.settings');
    }
}
EOF

chmod 644 "$REMOTE_PATH"

echo "✅ Proteksi Anti Akses Settings berhasil dipasang!"
echo "📂 Lokasi file: $REMOTE_PATH"
echo "🗂️ Backup file lama: $BACKUP_PATH (jika sebelumnya ada)"
echo "🔒 Hanya Admin (ID 1) yang bisa Akses Settings."
