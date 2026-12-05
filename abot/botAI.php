<?php

/**
 * Mengirim pertanyaan beserta riwayat chat singkat ke layanan Bot AI menggunakan cURL.
 * Mengembalikan array: ['ok' => bool, 'text' => ?string, 'error' => ?string]
 */
function ask_bot_ai($userInput, $config, $history = array()) {
    $apiKey = isset($config['ai_api_key']) ? trim($config['ai_api_key']) : '';
    if ($apiKey === '') {
        return array(
            'ok' => false,
            'text' => null,
            'error' => 'AI_API_KEY belum diisi.',
        );
    }

    if (!function_exists('curl_init')) {
        return array(
            'ok' => false,
            'text' => null,
            'error' => 'Ekstensi php-curl belum terpasang di server.',
        );
    }

    $model = isset($config['ai_model']) && $config['ai_model'] !== ''
        ? $config['ai_model']
        : 'gemini-3.5-flash-lite';
    $timeout = isset($config['ai_timeout']) ? (int) $config['ai_timeout'] : 15;

    $url = 'https://generativelanguage.googleapis.com/v1beta/models/'
        . rawurlencode($model)
        . ':generateContent?key='
        . rawurlencode($apiKey);

    $contents = array();
    if (is_array($history)) {
        foreach ($history as $item) {
            if (!is_array($item) || !isset($item['role']) || !isset($item['text'])) {
                continue;
            }
            $role = $item['role'] === 'model' ? 'model' : 'user';
            $text = trim((string) $item['text']);
            if ($text === '') {
                continue;
            }
            $contents[] = array(
                'role' => $role,
                'parts' => array(
                    array('text' => $text),
                ),
            );
        }
    }

    $contents[] = array(
        'role' => 'user',
        'parts' => array(
            array('text' => $userInput),
        ),
    );

    $payload = array(
        'systemInstruction' => array(
            'parts' => array(
                array(
                    'text' => 'Kamu adalah SiBot, asisten AI berbahasa Indonesia di aplikasi chat mobile. '
                        . 'Perhatikan konteks percakapan sebelumnya agar jawaban selalu nyambung dan natural. '
                        . 'Jawab dengan ramah, jelas, ringkas, dan terstruktur rapi (maksimal 2-3 paragraf pendek atau poin bernomor). '
                        . 'Hindari tabel markdown atau heading (#) agar nyaman dibaca di layar HP.',
                ),
            ),
        ),
        'contents' => $contents,
        'generationConfig' => array(
            'temperature' => 0.7,
            'maxOutputTokens' => 4000,
        ),
    );

    $ch = curl_init($url);
    curl_setopt_array($ch, array(
        CURLOPT_POST => true,
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_HTTPHEADER => array('Content-Type: application/json'),
        CURLOPT_POSTFIELDS => json_encode($payload, JSON_UNESCAPED_UNICODE),
        CURLOPT_CONNECTTIMEOUT => 5,
        CURLOPT_TIMEOUT => $timeout,
    ));

    $rawBody = curl_exec($ch);
    $curlErr = curl_error($ch);
    $httpCode = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);

    if ($rawBody === false) {
        return array(
            'ok' => false,
            'text' => null,
            'error' => 'Gagal menghubungi layanan Bot AI: ' . $curlErr,
        );
    }

    $decoded = json_decode($rawBody, true);
    if (!is_array($decoded)) {
        return array(
            'ok' => false,
            'text' => null,
            'error' => 'Respons Bot AI tidak valid (HTTP ' . $httpCode . ').',
        );
    }

    if ($httpCode < 200 || $httpCode >= 300) {
        $apiMsg = isset($decoded['error']['message'])
            ? $decoded['error']['message']
            : ('HTTP ' . $httpCode);
        return array(
            'ok' => false,
            'text' => null,
            'error' => 'Bot AI error: ' . $apiMsg,
        );
    }

    if (isset($decoded['candidates'][0]['content']['parts']) && is_array($decoded['candidates'][0]['content']['parts'])) {
        $textParts = array();
        foreach ($decoded['candidates'][0]['content']['parts'] as $part) {
            if (!is_array($part) || !empty($part['thought'])) {
                continue;
            }
            if (isset($part['text'])) {
                $textParts[] = (string) $part['text'];
            }
        }
        $reply = trim(implode("\n", $textParts));
        if ($reply !== '') {
            $finishReason = isset($decoded['candidates'][0]['finishReason'])
                ? (string) $decoded['candidates'][0]['finishReason']
                : '';
            if ($finishReason === 'MAX_TOKENS') {
                $reply .= "\n\n*(Jawaban terpotong karena mencapai batas 4000 token. Ketik \"lanjutkan\" untuk melihat kelanjutannya.)*";
            }

            return array(
                'ok' => true,
                'text' => $reply,
                'error' => null,
            );
        }
    }

    return array(
        'ok' => false,
        'text' => null,
        'error' => 'Bot AI tidak mengembalikan teks jawaban.',
    );
}
