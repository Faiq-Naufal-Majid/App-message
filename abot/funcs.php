<?php

function load_data($file_name) {
    if (!file_exists($file_name) || !is_readable($file_name)) {
        return false;
    }

    $json_data = file_get_contents($file_name);
    if ($json_data === false) {
        return false;
    }

    $decoded = json_decode($json_data, true);
    if (!is_array($decoded)) {
        return false;
    }

    return $decoded;
}

function normalize($input) {
    $clean = strtolower(trim((string) $input));
    // Bersihkan tanda baca dan simbol, pertahankan huruf, angka, dan spasi
    $clean = preg_replace('/[^a-z0-9\s]/', ' ', $clean);
    // Rapikan spasi ganda menjadi satu spasi
    $clean = preg_replace('/\s+/', ' ', $clean);
    return trim($clean);
}

/**
 * Menghitung skor kemiripan gabungan (0 - 100):
 * - Kecocokan persis = 100
 * - Kombinasi similar_text (60%) + kemiripan kata/token Jaccard (40%)
 *   agar pertanyaan yang berbeda konteks tidak mudah salah cocok.
 */
function calculate_similarity($normalizedInput, $normalizedPattern) {
    if ($normalizedInput === '' || $normalizedPattern === '') {
        return 0.0;
    }

    if ($normalizedInput === $normalizedPattern) {
        return 100.0;
    }

    $charScore = 0.0;
    similar_text($normalizedInput, $normalizedPattern, $charScore);

    $inputWords = array_values(array_unique(explode(' ', $normalizedInput)));
    $patternWords = array_values(array_unique(explode(' ', $normalizedPattern)));

    $commonWords = array_intersect($inputWords, $patternWords);
    $unionWords = array_unique(array_merge($inputWords, $patternWords));

    $wordScore = count($unionWords) > 0
        ? (count($commonWords) / count($unionWords)) * 100.0
        : 0.0;

    return ($charScore * 0.6) + ($wordScore * 0.4);
}

/**
 * Mencari entri paling mirip di data.json beserta skor kemiripannya.
 */
function match_qna($input, $qna) {
    if (!is_array($qna) || empty($qna)) {
        return array(
            'score' => 0.0,
            'pattern' => null,
            'response' => null,
        );
    }

    $normalizedInput = normalize($input);
    $bestIdx = -1;
    $bestScore = -1.0;

    for ($i = 0; $i < count($qna); $i++) {
        if (
            !isset($qna[$i]['input']) ||
            !isset($qna[$i]['response']) ||
            !is_array($qna[$i]['response']) ||
            empty($qna[$i]['response'])
        ) {
            continue;
        }

        $normalizedPattern = normalize($qna[$i]['input']);
        $score = calculate_similarity($normalizedInput, $normalizedPattern);

        if ($score > $bestScore) {
            $bestScore = $score;
            $bestIdx = $i;
        }
    }

    if ($bestIdx === -1) {
        return array(
            'score' => 0.0,
            'pattern' => null,
            'response' => null,
        );
    }

    $responses = $qna[$bestIdx]['response'];
    $selIdx = random_int(0, count($responses) - 1);

    return array(
        'score' => round($bestScore, 2),
        'pattern' => $qna[$bestIdx]['input'],
        'response' => $responses[$selIdx],
    );
}

/**
 * Helper kompatibel untuk CLI (test.php) atau pemanggilan sederhana.
 */
function get_response($input, $qna, $threshold = 65.0) {
    $match = match_qna($input, $qna);

    if ($match['response'] !== null && $match['score'] >= $threshold) {
        return $match['response'];
    }

    return 'Maaf, aku belum mengerti pertanyaan itu. Coba tanyakan dengan kalimat lain ya!';
}

function scoredump($input, $qna) {
    $normalizedInput = normalize($input);
    for ($i = 0; $i < count($qna); $i++) {
        $pattern = isset($qna[$i]['input']) ? $qna[$i]['input'] : '';
        $score = calculate_similarity($normalizedInput, normalize($pattern));
        $preview = isset($qna[$i]['response']) && is_array($qna[$i]['response'])
            ? implode(' | ', $qna[$i]['response'])
            : '';
        echo $input . ' <> ' . $pattern . ' (' . round($score, 2) . "%)\t" . $preview . "\n";
    }
}
