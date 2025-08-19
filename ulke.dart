class Ulke {
  final String ad;
  final String bayrak;
  final String aciklama;
  final String resim;
  final UlkeBilgi bilgi;
  final List<GezilecekYer> dogalGuzellikler;
  final List<GezilecekYer> beseriGuzellikler;
  final List<Otel> oteller;
  final List<Lokanta> lokantalar;

  Ulke({
    required this.ad,
    required this.bayrak,
    required this.aciklama,
    required this.resim,
    required this.bilgi,
    required this.dogalGuzellikler,
    required this.beseriGuzellikler,
    required this.oteller,
    required this.lokantalar,
  });

  List<GezilecekYer> get tumGezilecekYerler => [...dogalGuzellikler, ...beseriGuzellikler];
}

class UlkeBilgi {
  final String baskent;
  final String para;
  final String dil;
  final String nufus;
  final String yuzolcum;
  final String kita;
  final String saat;
  final String iklim;
  final String din;
  final String siyasi;

  UlkeBilgi({
    required this.baskent,
    required this.para,
    required this.dil,
    required this.nufus,
    required this.yuzolcum,
    required this.kita,
    required this.saat,
    required this.iklim,
    required this.din,
    required this.siyasi,
  });
}

class GezilecekYer {
  final String ad;
  final String aciklama;
  final String resim;
  final double puan;
  final String konum;
  final String kategori;
  final String website;
  final String telefon;
  final String calismaeSaati;
  final String girisUcreti;
  final String ulasim;
  final String ipuclari;
  bool isFavorite;

  GezilecekYer({
    required this.ad,
    required this.aciklama,
    required this.resim,
    required this.puan,
    required this.konum,
    required this.kategori,
    required this.website,
    required this.telefon,
    required this.calismaeSaati,
    required this.girisUcreti,
    required this.ulasim,
    required this.ipuclari,
    this.isFavorite = false,
  });
}

class Otel {
  final String ad;
  final String aciklama;
  final String resim;
  final double puan;
  final String konum;
  final String website;
  final String telefon;
  final String fiyatAraligi;
  final List<String> ozellikler;
  final String checkinCheckout;
  bool isFavorite;

  Otel({
    required this.ad,
    required this.aciklama,
    required this.resim,
    required this.puan,
    required this.konum,
    required this.website,
    required this.telefon,
    required this.fiyatAraligi,
    required this.ozellikler,
    required this.checkinCheckout,
    this.isFavorite = false,
  });
}

class Lokanta {
  final String ad;
  final String aciklama;
  final String resim;
  final double puan;
  final String konum;
  final String mutfakTuru;
  final String website;
  final String telefon;
  final String calismaeSaati;
  final String fiyatAraligi;
  final List<String> oneriler;
  bool isFavorite;

  Lokanta({
    required this.ad,
    required this.aciklama,
    required this.resim,
    required this.puan,
    required this.konum,
    required this.mutfakTuru,
    required this.website,
    required this.telefon,
    required this.calismaeSaati,
    required this.fiyatAraligi,
    required this.oneriler,
    this.isFavorite = false,
  });
}