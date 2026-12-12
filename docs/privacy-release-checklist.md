# Zikir Halkası — Yayın öncesi gizlilik gereksinimleri

Bu belge yayınlanabilir hukuki metin değil, geliştirme kontrol listesidir.

## KVKK aydınlatması
- Veri sorumlusunun gerçek kimliği ve iletişim adresi belirlenmeli.
- E-posta, kullanıcı adı, hesap kimliği ve isteğe bağlı fotoğraf için amaç, hukuki sebep, alıcılar, toplama yöntemi ve saklama süreleri açıklanmalı.
- Firebase hizmetleri ve olası yurt dışı aktarımları değerlendirilmeli.
- KVKK madde 11 kapsamındaki haklar ve başvuru kanalı açıklanmalı.
- Dini inanç ve sağlık bilgisi gibi özel nitelikli veriler varsayılan olarak buluta aktarılmamalı.

## Üyelik
- Aydınlatmanın okunması ile kullanım koşullarının kabulü ayrı kaydedilmeli.
- Gerekli olduğu durumlarda açık rıza ayrı, isteğe bağlı ve geri alınabilir olmalı.
- Sözleşme sürümü ve sunucu zamanı hesap bazında tutulmalı.
- Çocukların güvenliği, yaşa uygun erişim ve gerekli veli izinleri değerlendirilmeden gerçek üyelik açılmamalı.

## Topluluk
- Kişisel bilgi paylaşımı, taciz ve spam yasaklanmalı.
- Şikayet, engelleme ve moderasyon işlevleri yayın öncesi test edilmeli.
- Özel profiller ve kişisel kayıtlar varsayılan olarak kapalı olmalı.

## Hesap silme
- Yeniden kimlik doğrulama, ilişkili veri ve görsellerin temizlenmesi, oturum kapatma ve hata halinde tekrar deneme sağlanmalı.

## Yayın engelleri
- Hukuki metinlerin gerçek işletmeci bilgileriyle tamamlanması ve incelenmesi.
- Firestore kurallarının emülatörde test edilmesi ve sunucuya uygulanması.
- Gerçek cihazda üyelik ve hesap silme testleri.
- Bu şartlar tamamlanmadan ENABLE_REAL_AUTH kapalı kalır.
