<?php

/**
 * Memuat konfigurasi dari file .env lokal (jika ada) tanpa library eksternal.
 */
function load_env_file($path) {
    $vars = array();
    if (!file_exists($path) || !is_readable($path)) {
        return $vars;
    }

    $lines = file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    if ($lines === false) {
        return $vars;
    }

    foreach ($lines as $line) {
        $trimmed = trim($line);
        if ($trimmed === '' || strpos($trimmed, '#') === 0) {
            continue;
        }

        $eqPos = strpos($trimmed, '=');
        if ($eqPos === false) {
            continue;
        }

        $key = trim(substr($trimmed, 0, $eqPos));
        $value = trim(substr($trimmed, $eqPos + 1));

        // Hapus tanda kutip pembungkus jika ada
        $len = strlen($value);
        if (
            $len >= 2 &&
            (($value[0] === '"' && $value[$len - 1] === '"') ||
             ($value[0] === "'" && $value[$len - 1] === "'"))
        ) {
            $value = substr($value, 1, -1);
        }

        $vars[$key] = $value;
    }

    return $vars;
}

function env_value($envMap, $key, $default = '') {
    if (isset($envMap[$key]) && $envMap[$key] !== '') {
        return $envMap[$key];
    }

    $sysVal = getenv($key);
    if ($sysVal !== false && $sysVal !== '') {
        return $sysVal;
    }

    return $default;
}

function load_config() {
    $envMap = load_env_file(__DIR__ . '/.env');

    $timezone = env_value($envMap, 'APP_TIMEZONE', 'Asia/Jakarta');
    @date_default_timezone_set($timezone);

    $threshold = (float) env_value($envMap, 'QNA_THRESHOLD', '65');
    if ($threshold < 0) {
        $threshold = 0;
    } elseif ($threshold > 100) {
        $threshold = 100;
    }

    $maxLen = (int) env_value($envMap, 'MAX_INPUT_LENGTH', '500');
    if ($maxLen < 10) {
        $maxLen = 500;
    }

    $aiTimeout = (int) env_value($envMap, 'AI_TIMEOUT', '15');
    if ($aiTimeout < 3) {
        $aiTimeout = 15;
    }

    return array(
        'api_key' => env_value($envMap, 'APP_API_KEY', 'qna-st407'),
        'timezone' => $timezone,
        'bot_mode' => strtolower(env_value($envMap, 'BOT_MODE', 'hybrid')),
        'qna_threshold' => $threshold,
        'max_input_length' => $maxLen,
        'ai_api_key' => env_value($envMap, 'AI_API_KEY', ''),
        'ai_model' => env_value($envMap, 'AI_MODEL', 'gemini-3.5-flash-lite'),
        'ai_timeout' => $aiTimeout,
        'data_file' => __DIR__ . '/data.json',
    );
}
