<?php

namespace App\Support;

/**
 * Port dari vendor_validators.dart dan isValidPhone() di aplikasi Flutter,
 * supaya aturan yang sama dijalankan juga di server (aplikasi tidak bisa dipercaya sepenuhnya).
 */
class Validators
{
    private const PROVINCE_CODES = [
        11, 12, 13, 14, 15, 16, 17, 18, 19, 21,
        31, 32, 33, 34, 35, 36, 51, 52, 53,
        61, 62, 63, 64, 65, 71, 72, 73, 74, 75, 76,
        81, 82, 91, 92, 93, 94, 95, 96,
    ];

    public static function digitsOnly(string $s): string
    {
        return preg_replace('/[^0-9]/', '', $s) ?? '';
    }

    /** Nomor HP seluler Indonesia: 08xx..., 628xx..., atau +628xx... */
    public static function isValidPhone(string $raw): bool
    {
        $s = preg_replace('/[\s-]/', '', $raw) ?? '';

        return (bool) preg_match('/^(\+62|62|0)8[1-9][0-9]{7,10}$/', $s);
    }

    /** Samakan semua format ke 08xxxxxxxxxx. */
    public static function normalizePhone(string $raw): string
    {
        $s = preg_replace('/[\s-]/', '', $raw) ?? '';
        $s = preg_replace('/^(\+62|62)/', '0', $s) ?? $s;

        return $s;
    }

    /** Pesan kesalahan NIK yang spesifik, atau null kalau valid. */
    public static function nikError(string $raw): ?string
    {
        $t = str_replace(' ', '', $raw);
        if ($t === '') {
            return 'Enter your 16-digit NIK';
        }
        if (self::digitsOnly($t) !== $t) {
            return 'NIK can only contain digits';
        }
        if (strlen($t) !== 16) {
            return 'NIK must be 16 digits (now '.strlen($t).')';
        }

        $province = (int) substr($t, 0, 2);
        $day = (int) substr($t, 6, 2);
        $month = (int) substr($t, 8, 2);
        $serial = (int) substr($t, 12, 4);

        if (! in_array($province, self::PROVINCE_CODES, true)) {
            return 'The first 2 digits (province code) are not valid';
        }
        if ($day > 40) {
            $day -= 40; // perempuan
        }
        if ($day < 1 || $day > 31) {
            return 'Digits 7-8 (birth date) are not valid. Use 01-31, or 41-71 for women';
        }
        if ($month < 1 || $month > 12) {
            return 'Digits 9-10 (birth month) must be 01-12';
        }
        if ($serial === 0) {
            return 'The last 4 digits cannot be 0000';
        }

        return null;
    }

    /** NIB (Nomor Induk Berusaha) 13 digit. */
    public static function isValidNib(string $raw): bool
    {
        $s = preg_replace('/\s/', '', $raw) ?? '';

        return strlen($s) === 13 && self::digitsOnly($s) === $s;
    }

    /** NPWP 15 atau 16 digit (titik/strip diabaikan). */
    public static function isValidNpwp(string $raw): bool
    {
        $len = strlen(self::digitsOnly($raw));

        return $len === 15 || $len === 16;
    }

    public static function isValidAccountNumber(string $raw): bool
    {
        return (bool) preg_match('/^[0-9]{8,16}$/', preg_replace('/\s/', '', $raw) ?? '');
    }

    private static function normalizeName(string $s): string
    {
        $s = strtolower($s);
        $s = preg_replace('/[^a-z\s]/', ' ', $s) ?? '';
        $tokens = array_values(array_filter(preg_split('/\s+/', $s) ?: [], fn ($t) => $t !== ''));
        sort($tokens);

        return implode(' ', $tokens);
    }

    /** Nama pemilik rekening harus sama dengan nama di KTP (urutan kata & huruf besar diabaikan). */
    public static function namesMatch(string $a, string $b): bool
    {
        $na = self::normalizeName($a);

        return $na !== '' && $na === self::normalizeName($b);
    }

    public static function maskNik(string $nik): string
    {
        $s = self::digitsOnly($nik);
        if (strlen($s) < 8) {
            return $s;
        }

        return substr($s, 0, 4).str_repeat('*', strlen($s) - 8).substr($s, -4);
    }

    public static function maskAccount(string $number): string
    {
        $s = preg_replace('/\s/', '', $number) ?? '';
        if (strlen($s) <= 4) {
            return $s;
        }

        return str_repeat('*', strlen($s) - 4).substr($s, -4);
    }
}
