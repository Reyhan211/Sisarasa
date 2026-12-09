<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = ['name', 'email', 'password', 'phone'];

    protected $hidden = ['password', 'remember_token'];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'phone_verified_at' => 'datetime',
            'password' => 'hashed',
            'is_admin' => 'boolean',
        ];
    }

    public function settings(): HasOne
    {
        return $this->hasOne(UserSetting::class);
    }

    public function addresses(): HasMany
    {
        return $this->hasMany(Address::class);
    }

    public function store(): HasOne
    {
        return $this->hasOne(Store::class);
    }

    public function vendorApplication(): HasOne
    {
        return $this->hasOne(VendorApplication::class);
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class);
    }

    public function favoriteStores(): BelongsToMany
    {
        return $this->belongsToMany(Store::class, 'favorites')->withPivot('created_at');
    }

    public function appNotifications(): HasMany
    {
        return $this->hasMany(AppNotification::class);
    }

    /** Syarat memesan: nomor HP terisi dan sudah diverifikasi lewat kode. */
    public function canOrder(): bool
    {
        return filled($this->phone) && $this->phone_verified_at !== null;
    }

    /** none | pending | rejected | approved — sama dengan enum VendorStatus di aplikasi. */
    public function vendorStatus(): string
    {
        if ($this->store()->exists()) {
            return 'approved';
        }

        return $this->vendorApplication?->status ?? 'none';
    }

    /** Pengaturan pengguna; dibuat dengan nilai bawaan saat pertama kali diakses. */
    public function ensureSettings(): UserSetting
    {
        if ($this->settings) {
            return $this->settings;
        }

        $settings = $this->settings()->firstOrCreate([], UserSetting::defaults())->refresh();

        // Simpan di relasi supaya pemanggilan berikutnya (dan $user->settings) tidak null.
        $this->setRelation('settings', $settings);

        return $settings;
    }
}