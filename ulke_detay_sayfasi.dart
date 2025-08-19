import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/ulke.dart';
import '../services/favorites_service.dart';

class UlkeDetaySayfasi extends StatefulWidget {
  final Ulke ulke;

  const UlkeDetaySayfasi({super.key, required this.ulke});

  @override
  _UlkeDetaySayfasiState createState() => _UlkeDetaySayfasiState();
}

class _UlkeDetaySayfasiState extends State<UlkeDetaySayfasi>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  final FavoritesService _favoritesService = FavoritesService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _animationController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleFavorite(dynamic item) {
    setState(() {
      _favoritesService.toggleFavorite(item);
    });
    
    String itemName = '';
    if (item is GezilecekYer) {
      itemName = item.ad;
    } else if (item is Otel) {
      itemName = item.ad;
    } else if (item is Lokanta) {
      itemName = item.ad;
    }
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          item.isFavorite ? '$itemName favorilere eklendi!' : '$itemName favorilerden çıkarıldı!',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: item.isFavorite ? Colors.green : Colors.orange,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _openLocation(String konum) async {
    if (konum.isEmpty) return;
    
    try {
      final encodedLocation = Uri.encodeComponent(konum);
      final mapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encodedLocation');
      
      if (await canLaunchUrl(mapsUrl)) {
        await launchUrl(mapsUrl, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Konum açılamadı'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Konum açılırken hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildInfoCard(String baslik, String icerik, IconData icon) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Theme.of(context).primaryColor,
              size: 24,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  icerik,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGezilecekYerCard(GezilecekYer yer) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                GestureDetector(
                  onTap: () => _openLocation(yer.konum),
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.25,
                      width: double.infinity,
                      child: Image.network(
                        yer.resim,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.image_not_supported,
                              size: 50,
                              color: Colors.grey[600],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: () => _toggleFavorite(yer),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: yer.isFavorite ? Colors.red : Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        yer.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: yer.isFavorite ? Colors.white : Colors.red,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          yer.puan.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          yer.ad,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          yer.kategori,
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    yer.aciklama,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 12),
                  ExpansionTile(
                    title: Text(
                      'Detaylar',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    children: [
                      _buildDetailRow(Icons.location_on, 'Konum', yer.konum),
                      _buildDetailRow(Icons.access_time, 'Çalışma Saati', yer.calismaeSaati),
                      _buildDetailRow(Icons.euro, 'Giriş Ücreti', yer.girisUcreti),
                      _buildDetailRow(Icons.directions_bus, 'Ulaşım', yer.ulasim),
                      _buildDetailRow(Icons.phone, 'Telefon', yer.telefon),
                      _buildDetailRow(Icons.web, 'Website', yer.website),
                      _buildDetailRow(Icons.lightbulb, 'İpuçları', yer.ipuclari),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String baslik, String icerik) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.grey[600],
          ),
          SizedBox(width: 8),
          Text(
            '$baslik: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              icerik,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtelCard(Otel otel) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                GestureDetector(
                  onTap: () => _openLocation(otel.konum),
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.25,
                      width: double.infinity,
                      child: Image.network(
                        otel.resim,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.hotel,
                              size: 50,
                              color: Colors.grey[600],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: () => _toggleFavorite(otel),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: otel.isFavorite ? Colors.red : Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        otel.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: otel.isFavorite ? Colors.white : Colors.red,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          otel.puan.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otel.ad,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    otel.aciklama,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 12),
                  ExpansionTile(
                    title: Text(
                      'Detaylar',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    children: [
                      _buildDetailRow(Icons.location_on, 'Konum', otel.konum),
                      _buildDetailRow(Icons.euro, 'Fiyat Aralığı', otel.fiyatAraligi),
                      _buildDetailRow(Icons.schedule, 'Check-in/out', otel.checkinCheckout),
                      _buildDetailRow(Icons.phone, 'Telefon', otel.telefon),
                      _buildDetailRow(Icons.web, 'Website', otel.website),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.star_border, size: 18, color: Colors.grey[600]),
                            SizedBox(width: 8),
                            Text('Özellikler: ', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            Expanded(
                              child: Wrap(
                                spacing: 4,
                                children: otel.ozellikler.map((ozellik) => 
                                  Chip(
                                    label: Text(ozellik, style: TextStyle(fontSize: 10)),
                                    backgroundColor: Colors.blue.shade50,
                                  )
                                ).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLokantaCard(Lokanta lokanta) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                GestureDetector(
                  onTap: () => _openLocation(lokanta.konum),
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.25,
                      width: double.infinity,
                      child: Image.network(
                        lokanta.resim,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.restaurant,
                              size: 50,
                              color: Colors.grey[600],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: () => _toggleFavorite(lokanta),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: lokanta.isFavorite ? Colors.red : Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            spreadRadius: 1,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        lokanta.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: lokanta.isFavorite ? Colors.white : Colors.red,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(width: 4),
                        Text(
                          lokanta.puan.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lokanta.ad,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          lokanta.mutfakTuru,
                          style: TextStyle(
                            color: Colors.orange.shade700,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    lokanta.aciklama,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 12),
                  ExpansionTile(
                    title: Text(
                      'Detaylar',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    children: [
                      _buildDetailRow(Icons.location_on, 'Konum', lokanta.konum),
                      _buildDetailRow(Icons.access_time, 'Çalışma Saati', lokanta.calismaeSaati),
                      _buildDetailRow(Icons.euro, 'Fiyat Aralığı', lokanta.fiyatAraligi),
                      _buildDetailRow(Icons.phone, 'Telefon', lokanta.telefon),
                      _buildDetailRow(Icons.web, 'Website', lokanta.website),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.restaurant_menu, size: 18, color: Colors.grey[600]),
                            SizedBox(width: 8),
                            Text('Öneriler: ', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            Expanded(
                              child: Wrap(
                                spacing: 4,
                                children: lokanta.oneriler.map((oneri) => 
                                  Chip(
                                    label: Text(oneri, style: TextStyle(fontSize: 10)),
                                    backgroundColor: Colors.orange.shade50,
                                  )
                                ).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            SliverAppBar(
              expandedHeight: MediaQuery.of(context).size.height * 0.35,
              floating: false,
              pinned: true,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.share, color: Colors.white),
                  onPressed: () {
                    Share.share(
                      '${widget.ulke.ad} hakkında bilgi alın! ${widget.ulke.aciklama}',
                      subject: 'Avrupa Rehberi - ${widget.ulke.ad}',
                    );
                  },
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  '${widget.ulke.bayrak} ${widget.ulke.ad}',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      Shadow(
                        offset: Offset(1, 1),
                        blurRadius: 3,
                        color: Colors.black.withOpacity(0.7),
                      ),
                    ],
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      widget.ulke.resim,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: Icon(
                            Icons.image_not_supported,
                            size: 100,
                            color: Colors.grey[600],
                          ),
                        );
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: Column(
          children: [
            Container(
              color: Theme.of(context).primaryColor,
              child: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 10),
                unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 9),
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(
                    icon: Icon(Icons.info, size: 18),
                    text: 'Bilgiler',
                  ),
                  Tab(
                    icon: Icon(Icons.nature, size: 18),
                    text: 'Doğal',
                  ),
                  Tab(
                    icon: Icon(Icons.account_balance, size: 18),
                    text: 'Beşeri',
                  ),
                  Tab(
                    icon: Icon(Icons.hotel, size: 18),
                    text: 'Oteller',
                  ),
                  Tab(
                    icon: Icon(Icons.restaurant, size: 18),
                    text: 'Lokantalar',
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Bilgiler Tab
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        children: [
                          Container(
                            margin: EdgeInsets.all(16),
                            padding: EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  spreadRadius: 2,
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              widget.ulke.aciklama,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.6,
                                color: Colors.grey[700],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          _buildInfoCard('Başkent', widget.ulke.bilgi.baskent, Icons.location_city),
                          _buildInfoCard('Para Birimi', widget.ulke.bilgi.para, Icons.euro),
                          _buildInfoCard('Resmi Dil', widget.ulke.bilgi.dil, Icons.language),
                          _buildInfoCard('Nüfus', widget.ulke.bilgi.nufus, Icons.people),
                          _buildInfoCard('Yüzölçüm', widget.ulke.bilgi.yuzolcum, Icons.map),
                          _buildInfoCard('Kıta', widget.ulke.bilgi.kita, Icons.public),
                          _buildInfoCard('Saat Dilimi', widget.ulke.bilgi.saat, Icons.access_time),
                          _buildInfoCard('İklim', widget.ulke.bilgi.iklim, Icons.wb_sunny),
                          _buildInfoCard('Din', widget.ulke.bilgi.din, Icons.church),
                          _buildInfoCard('Siyasi Yapı', widget.ulke.bilgi.siyasi, Icons.account_balance),
                        ],
                      ),
                    ),
                  ),
                  // Doğal Güzellikler Tab
                  widget.ulke.dogalGuzellikler.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.nature, size: 80, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'Bu ülkede henüz doğal güzellik bilgisi bulunmuyor',
                                style: TextStyle(color: Colors.grey, fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          itemCount: widget.ulke.dogalGuzellikler.length,
                          itemBuilder: (context, index) {
                            final yer = widget.ulke.dogalGuzellikler[index];
                            return _buildGezilecekYerCard(yer);
                          },
                        ),
                  // Beşeri Güzellikler Tab
                  widget.ulke.beseriGuzellikler.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.account_balance, size: 80, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'Bu ülkede henüz beşeri güzellik bilgisi bulunmuyor',
                                style: TextStyle(color: Colors.grey, fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          itemCount: widget.ulke.beseriGuzellikler.length,
                          itemBuilder: (context, index) {
                            final yer = widget.ulke.beseriGuzellikler[index];
                            return _buildGezilecekYerCard(yer);
                          },
                        ),
                  // Oteller Tab
                  widget.ulke.oteller.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.hotel, size: 80, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'Bu ülkede henüz otel bilgisi bulunmuyor',
                                style: TextStyle(color: Colors.grey, fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          itemCount: widget.ulke.oteller.length,
                          itemBuilder: (context, index) {
                            final otel = widget.ulke.oteller[index];
                            return _buildOtelCard(otel);
                          },
                        ),
                  // Lokantalar Tab
                  widget.ulke.lokantalar.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.restaurant, size: 80, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'Bu ülkede henüz lokanta bilgisi bulunmuyor',
                                style: TextStyle(color: Colors.grey, fontSize: 16),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          itemCount: widget.ulke.lokantalar.length,
                          itemBuilder: (context, index) {
                            final lokanta = widget.ulke.lokantalar[index];
                            return _buildLokantaCard(lokanta);
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}