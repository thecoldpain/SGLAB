<?php
require_once __DIR__ . '/vendor/GoogleAuthenticator.php';
require_once __DIR__ . '/DataManager.php';

class Google2FA {
    private $ga;
    private $dm;

    public function __construct() {
        $this->ga = new GoogleAuthenticator();
        $this->dm = new DataManager();
    }

    public function is2FAEnabled($username) {
        $data = $this->dm->get2FAData($username);
        return $data['enabled'] && !empty($data['secret']);
    }

    public function activate2FA($username) {
        $secret = $this->ga->createSecret();
        $qrUrl = $this->ga->getQRCodeGoogleUrl($username, $secret, 'SGLAB');
        return ['secret' => $secret, 'qr_url' => $qrUrl];
    }

    public function verifyAndSave($username, $secret, $code) {
        if ($this->ga->verifyCode($secret, $code)) {
            return $this->dm->set2FAData($username, $secret, true);
        }
        return false;
    }

    public function verifyLogin($username, $code) {
        $data = $this->dm->get2FAData($username);
        if (!$data['enabled'] || empty($data['secret'])) {
            return false;
        }
        return $this->ga->verifyCode($data['secret'], $code);
    }

    public function deactivate2FA($username) {
        return $this->dm->set2FAData($username, '', false);
    }

    public function getQRUrl($username) {
        $data = $this->dm->get2FAData($username);
        if (empty($data['secret'])) {
            return null;
        }
        return $this->ga->getQRCodeGoogleUrl($username, $data['secret'], 'SGLAB');
    }
}