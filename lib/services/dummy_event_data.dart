import 'package:flutter/material.dart';

import '../features/events/domain/event_model.dart';

class DummyEventData {
  DummyEventData._();

  static final List<Event> events = [
    // ── event_1 ── Synchronize Fest 2026 (Jakarta - Musik) ───────────────────
    // Foto: Konser musik festival panggung megah penuh kerumunan penonton
    Event(
      id: 'event_1',
      title: 'Synchronize Fest 2026',
      organizerName: 'Synchronize Event Organizer',
      description:
          'Festival musik multi-genre tahunan yang merayakan keberagaman musik Indonesia. Menampilkan puluhan musisi lintas dekade dan genre di berbagai panggung megah selama akhir pekan penuh musik dan kebersamaan.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2026, 12, 29, 15, 0),
      venue: 'Stadion Utama Gelora Bung Karno',
      city: 'Jakarta',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 9, 1),
      seatMapLayout: SeatMapLayout.concert,
      seatMapZones: const [
        SeatMapZone(
          name: 'VIP',
          color: Color(0xFF2563EB),
          left: 0.04,
          top: 0.20,
          width: 0.20,
          height: 0.52,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Festival',
          color: Color(0xFF64748B),
          left: 0.26,
          top: 0.20,
          width: 0.48,
          height: 0.52,
        ),
        SeatMapZone(
          name: 'Reguler',
          color: Color(0xFF16A34A),
          left: 0.76,
          top: 0.20,
          width: 0.20,
          height: 0.52,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_sync_1',
          name: 'Early Bird',
          price: 200000,
          totalStock: 50,
          soldCount: 50,
          description: 'Akses festival penuh, kuota sangat terbatas.',
        ),
        const TicketCategory(
          id: 'cat_sync_2',
          name: 'Reguler',
          price: 350000,
          totalStock: 200,
          soldCount: 120,
          description: 'Akses masuk festival penuh untuk semua panggung reguler.',
        ),
        const TicketCategory(
          id: 'cat_sync_3',
          name: 'VIP',
          price: 750000,
          totalStock: 50,
          soldCount: 10,
          description: 'Akses lounge VIP, jalur masuk khusus, dan viewing area depan.',
        ),
      ],
    ),

    // ── event_2 ── Bali International Marathon 2026 (Bali - Olahraga) ─────────
    // Foto: Rombongan pelari maraton / jogging berlari bersama di jalan
    Event(
      id: 'event_2',
      title: 'Bali International Marathon 2026',
      organizerName: 'PASI & Bali Athletics Association',
      description:
          'Ajang maraton internasional paling eksotis melintasi pesona sawah berundak Gianyar dan keindahan budaya Pulau Dewata Bali. Terbuka bagi pelari rekreasional hingga atlet profesional dengan sertifikasi rute internasional.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1452626038306-9aae5e071dd3?auto=format&fit=crop&w=800&q=80',
      category: 'Olahraga',
      eventDate: DateTime(2027, 1, 7, 5, 0),
      venue: 'Bali Safari & Marine Park, Gianyar',
      city: 'Bali',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 9, 15),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: 'Start / Full Marathon',
          color: Color(0xFFE8352A),
          left: 0.27,
          top: 0.20,
          width: 0.46,
          height: 0.18,
        ),
        SeatMapZone(
          name: '10K Run',
          color: Color(0xFFF97316),
          left: 0.27,
          top: 0.41,
          width: 0.46,
          height: 0.18,
        ),
        SeatMapZone(
          name: '5K Run',
          color: Color(0xFF16A34A),
          left: 0.27,
          top: 0.62,
          width: 0.46,
          height: 0.18,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_marathon_1',
          name: '5K Run',
          price: 150000,
          totalStock: 500,
          soldCount: 300,
          description: 'Kategori fun run 5K, cocok untuk pemula dan keluarga. Termasuk medali penamat.',
        ),
        const TicketCategory(
          id: 'cat_marathon_2',
          name: '10K Run',
          price: 200000,
          totalStock: 300,
          soldCount: 200,
          description: 'Rute 10 kilometer pemandangan khas Bali. Termasuk timing chip & jersey lomba.',
        ),
        const TicketCategory(
          id: 'cat_marathon_3',
          name: 'Full Marathon',
          price: 400000,
          totalStock: 100,
          soldCount: 40,
          description: 'Tantangan 42.195 km penuh keliling desa tradisional dan pantai Bali.',
        ),
      ],
    ),

    // ── event_3 ── Pameran Seni Nusantara Jogja (Yogyakarta - Seni) ───────────
    // Foto: Galeri seni rupa modern dengan instalasi lukisan dan pencahayaan kurator
    Event(
      id: 'event_3',
      title: 'Pameran Seni Nusantara Jogja',
      organizerName: 'Jogja Art Curators Collective',
      description:
          'Eksplorasi mahakarya seni rupa kontemporer dan batik tradisional karya maestro seniman Yogyakarta dan nusantara. Menghadirkan seni instalasi, patung, dan lokakarya interaktif.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1579783900882-c0d3dad7b119?auto=format&fit=crop&w=800&q=80',
      category: 'Seni',
      eventDate: DateTime(2026, 12, 15, 10, 0),
      venue: 'Jogja National Museum (JNM)',
      city: 'Yogyakarta',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 1),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Reguler',
          color: Color(0xFF7C3AED),
          left: 0.05,
          top: 0.20,
          width: 0.90,
          height: 0.30,
        ),
        SeatMapZone(
          name: 'VIP',
          color: Color(0xFFE8352A),
          left: 0.20,
          top: 0.56,
          width: 0.60,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_art_1',
          name: 'Reguler',
          price: 75000,
          totalStock: 300,
          soldCount: 50,
          description: 'Akses masuk seluruh ruang pameran JNM dan booklet katalog seni.',
        ),
        const TicketCategory(
          id: 'cat_art_2',
          name: 'VIP',
          price: 200000,
          totalStock: 50,
          soldCount: 5,
          description: 'Tur berpemandu kurator, katalog edisi cetak bertanda tangan, dan temu seniman.',
        ),
      ],
    ),

    // ── event_4 ── Bandung Tech Summit 2026 (Bandung - Seminar) ──────────────
    // Foto: Auditorium konferensi teknologi besar dengan pembicara di panggung & audiens
    Event(
      id: 'event_4',
      title: 'Bandung Tech Summit 2026',
      organizerName: 'Bandung Tech Innovators Association',
      description:
          'Konferensi teknologi terbesar di Kota Kembang yang mempertemukan developer, pendiri startup, dan venture capital. Membahas AI, komputasi awan, IoT, dan masa depan ekosistem digital Indonesia.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1540575467063-178a50c2df87?auto=format&fit=crop&w=800&q=80',
      category: 'Seminar',
      eventDate: DateTime(2026, 12, 20, 9, 0),
      venue: 'Trans Convention Centre Bandung',
      city: 'Bandung',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 5),
      seatMapLayout: SeatMapLayout.theater,
      seatMapZones: const [
        SeatMapZone(
          name: 'Reguler',
          color: Color(0xFF059669),
          left: 0.05,
          top: 0.20,
          width: 0.90,
          height: 0.35,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'VIP',
          color: Color(0xFFE8352A),
          left: 0.15,
          top: 0.58,
          width: 0.70,
          height: 0.22,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_tech_1',
          name: 'Reguler',
          price: 500000,
          totalStock: 200,
          soldCount: 80,
          description: 'Akses seluruh panggung konferensi, materi presentasi digital, dan e-sertifikat.',
        ),
        const TicketCategory(
          id: 'cat_tech_2',
          name: 'VIP',
          price: 1200000,
          totalStock: 50,
          soldCount: 15,
          description: 'Akses lounge networking VIP, lunch eksklusif bersama pembicara, dan fast track.',
        ),
      ],
    ),

    // ── event_5 ── Konser Akustik Senja Lombok (Lombok - Musik) ───────────────
    // Foto: Penyanyi solois akustik memainkan gitar dengan lampu hangat senja
    Event(
      id: 'event_5',
      title: 'Konser Akustik Senja Lombok',
      organizerName: 'Nada Pesisir Productions',
      description:
          'Malam hangat penuh alunan melodi gitar akustik syahdu berlatar keindahan matahari terbenam Pantai Senggigi Lombok. Pengalaman musikal santai bersama musisi indie ternama Indonesia.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2026, 12, 22, 17, 0),
      venue: 'Senggigi Beachfront Amphitheater',
      city: 'Lombok',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 10),
      seatMapLayout: SeatMapLayout.theater,
      seatMapZones: const [
        SeatMapZone(
          name: 'Tribun',
          color: Color(0xFF7C3AED),
          left: 0.05,
          top: 0.20,
          width: 0.90,
          height: 0.30,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Festival',
          color: Color(0xFFE8352A),
          left: 0.15,
          top: 0.54,
          width: 0.70,
          height: 0.26,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_akustik_1',
          name: 'Tribun',
          price: 180000,
          totalStock: 150,
          soldCount: 30,
          description: 'Tempat duduk bertingkat di tribun pasir dengan akustik audio jernih.',
        ),
        const TicketCategory(
          id: 'cat_akustik_2',
          name: 'Festival',
          price: 300000,
          totalStock: 100,
          soldCount: 20,
          description: 'Area berdiri paling dekat dengan panggung pantai untuk pengalaman terhangat.',
        ),
      ],
    ),

    // ── event_6 ── Surabaya Jazz Heritage Fest (Surabaya - Musik) ─────────────
    // Foto: Musisi memainkan saksofon jazz di panggung bernuansa pendar lampu panggung
    Event(
      id: 'event_6',
      title: 'Surabaya Jazz Heritage Fest',
      organizerName: 'East Java Jazz Forum',
      description:
          'Panggung apresiasi musisi jazz legendaris dan talenta jazz muda Jawa Timur. Suasana hangat berkelas dengan aransemen musik jazz, sentuhan kuliner malam khas Kota Pahlawan, dan jamming terbuka.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1511192336575-5a79af67a629?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2026, 12, 12, 16, 0),
      venue: 'Grand City Convention & Exhibition Hall',
      city: 'Surabaya',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 12),
      seatMapLayout: SeatMapLayout.concert,
      seatMapZones: const [
        SeatMapZone(
          name: 'Daily Pass',
          color: Color(0xFF64748B),
          left: 0.04,
          top: 0.20,
          width: 0.56,
          height: 0.52,
        ),
        SeatMapZone(
          name: 'VIP Lounge',
          color: Color(0xFFE8352A),
          left: 0.63,
          top: 0.20,
          width: 0.33,
          height: 0.52,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_jazz_1',
          name: 'Daily Pass',
          price: 250000,
          totalStock: 250,
          soldCount: 95,
          description: 'Akses penuh seluruh stage jazz untuk satu hari pementasan.',
        ),
        const TicketCategory(
          id: 'cat_jazz_2',
          name: 'VIP Lounge',
          price: 600000,
          totalStock: 60,
          soldCount: 18,
          description: 'Kursi baris depan, free flow mocktail, dan temu langsung musisi jazz.',
        ),
      ],
    ),

    // ── event_7 ── Indonesia Badminton Masters (Jakarta - Olahraga) ───────────
    // Foto: Raket bulutangkis dan shuttlecock di lapangan arena pertandingan
    Event(
      id: 'event_7',
      title: 'Indonesia Badminton Masters',
      organizerName: 'PBSI Official',
      description:
          'Turnamen bulutangkis dunia bergengsi menghadirkan pebulutangkis top dunia dalam pertarungan sengit memperebutkan gelar juara dan poin kualifikasi dunia di arena legendaris Istora.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?auto=format&fit=crop&w=800&q=80',
      category: 'Olahraga',
      eventDate: DateTime(2026, 12, 18, 13, 0),
      venue: 'Istora Senayan Gelora Bung Karno',
      city: 'Jakarta',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 14),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: 'Kategori 2 (Upper)',
          color: Color(0xFF64748B),
          left: 0.04,
          top: 0.20,
          width: 0.92,
          height: 0.20,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Kategori 1 (Lower)',
          color: Color(0xFF2563EB),
          left: 0.10,
          top: 0.43,
          width: 0.80,
          height: 0.18,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'VIP Courtside',
          color: Color(0xFFE8352A),
          left: 0.22,
          top: 0.64,
          width: 0.56,
          height: 0.16,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_badminton_1',
          name: 'Kategori 2 (Upper)',
          price: 125000,
          totalStock: 400,
          soldCount: 210,
          description: 'Tribun atas dengan pandangan lapang ke seluruh court pertandingan.',
        ),
        const TicketCategory(
          id: 'cat_badminton_2',
          name: 'Kategori 1 (Lower)',
          price: 275000,
          totalStock: 200,
          soldCount: 145,
          description: 'Tribun bawah dekat arena permainan untuk atmosfer riuh Istora.',
        ),
        const TicketCategory(
          id: 'cat_badminton_3',
          name: 'VIP Courtside',
          price: 850000,
          totalStock: 40,
          soldCount: 12,
          description: 'Sisi lapangan paling dekat dengan atlet, termasuk hospitality lounge eksklusif.',
        ),
      ],
    ),

    // ── event_8 ── Festival Kuliner Nusantara Medan (Medan - Seni/Kuliner) ────
    // Foto: Deretan sajian kuliner makanan lezat dan gerai food stalls autentik
    Event(
      id: 'event_8',
      title: 'Festival Kuliner Nusantara Medan',
      organizerName: 'Dinas Pariwisata & Kuliner Medan',
      description:
          'Pesta cita rasa kuliner legendaris autentik Kota Medan dan penjuru Sumatera. Menghadirkan lebih dari 100 gerai kuliner pusaka mulai dari durian, mie aceh, lontong medan, hingga kopi sidikalang.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?auto=format&fit=crop&w=800&q=80',
      category: 'Seni',
      eventDate: DateTime(2026, 12, 21, 11, 0),
      venue: 'Lapangan Merdeka Medan',
      city: 'Medan',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 16),
      seatMapLayout: SeatMapLayout.concert,
      seatMapZones: const [
        SeatMapZone(
          name: 'Entry Pass',
          color: Color(0xFF16A34A),
          left: 0.04,
          top: 0.20,
          width: 0.56,
          height: 0.52,
        ),
        SeatMapZone(
          name: 'Foodie Bundle',
          color: Color(0xFFF97316),
          left: 0.63,
          top: 0.20,
          width: 0.33,
          height: 0.52,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_kuliner_1',
          name: 'Entry Pass',
          price: 35000,
          totalStock: 600,
          soldCount: 180,
          description: 'Tiket masuk festival dan kupon diskon merchant kuliner pilihan.',
        ),
        const TicketCategory(
          id: 'cat_kuliner_2',
          name: 'Foodie Bundle',
          price: 120000,
          totalStock: 150,
          soldCount: 65,
          description: 'Termasuk voucher makan senilai Rp 100.000 dan merchandise totebag.',
        ),
      ],
    ),

    // ── event_9 ── AI & Data Science Masterclass (Surabaya - Seminar) ─────────
    // Foto: Suasana workshop teknologi data & AI, programmer dan laptop di ruang kelas
    Event(
      id: 'event_9',
      title: 'AI & Data Science Masterclass',
      organizerName: 'Data Science Indonesia Chapter Jatim',
      description:
          'Workshop intensif sehari penuh mendalami implementasi Large Language Models, Generative AI, dan pipeline data modern untuk engineer, analis data, dan pimpinan bisnis digital Surabaya.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1531482615713-2afd69097998?auto=format&fit=crop&w=800&q=80',
      category: 'Seminar',
      eventDate: DateTime(2027, 1, 5, 8, 30),
      venue: 'Auditorium Research Center ITS Surabaya',
      city: 'Surabaya',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 18),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'General Participant',
          color: Color(0xFF059669),
          left: 0.05,
          top: 0.20,
          width: 0.90,
          height: 0.32,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Executive Networking',
          color: Color(0xFFE8352A),
          left: 0.20,
          top: 0.56,
          width: 0.60,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_ai_1',
          name: 'General Participant',
          price: 450000,
          totalStock: 120,
          soldCount: 70,
          description: 'Akses workshop, source code notebook, sertifikat digital, dan coffee break.',
        ),
        const TicketCategory(
          id: 'cat_ai_2',
          name: 'Executive Networking',
          price: 950000,
          totalStock: 30,
          soldCount: 8,
          description: 'Termasuk private 1-on-1 mentorship session bersama praktisi AI senior.',
        ),
      ],
    ),

    // ── event_10 ── Bandung Heritage Loop Ride (Bandung - Olahraga) ───────────
    // Foto: Sekelompok pesepeda gowes bersama di jalan kota pagi hari yang sejuk
    Event(
      id: 'event_10',
      title: 'Bandung Heritage Loop Ride',
      organizerName: 'Komunitas Sepeda Priangan',
      description:
          'Gowes santai bersama ribuan pecinta sepeda melintasi koridor heritage Gedung Sate, Dago, dan Asia Afrika Bandung. Dilengkapi pos hidrasi, hiburan live acoustic, dan undian doorprize menarik.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1485965120184-e220f721d03e?auto=format&fit=crop&w=800&q=80',
      category: 'Olahraga',
      eventDate: DateTime(2026, 12, 13, 6, 0),
      venue: 'Plaza Gedung Sate Bandung',
      city: 'Bandung',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 20),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: 'Reguler Cyclist',
          color: Color(0xFF16A34A),
          left: 0.04,
          top: 0.20,
          width: 0.92,
          height: 0.26,
        ),
        SeatMapZone(
          name: 'Jersey Commemorative',
          color: Color(0xFFE8352A),
          left: 0.15,
          top: 0.50,
          width: 0.70,
          height: 0.26,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_gowes_1',
          name: 'Reguler Cyclist',
          price: 85000,
          totalStock: 350,
          soldCount: 110,
          description: 'Nomor sepeda resmi, refreshment kit, dan kupon undian doorprize.',
        ),
        const TicketCategory(
          id: 'cat_gowes_2',
          name: 'Jersey Commemorative',
          price: 225000,
          totalStock: 100,
          soldCount: 45,
          description: 'Termasuk official cycling jersey eksklusif edisi Bandung Loop 2026.',
        ),
      ],
    ),

    // ── event_11 ── Indonesia UI/UX Design Summit 2026 (Online / Zoom) ────────
    // Foto: Desainer produk digital bekerja di laptop membuat antarmuka UI/UX modern
    Event(
      id: 'event_11',
      title: 'Indonesia UI/UX Design Summit 2026',
      organizerName: 'Design Leaders Indonesia',
      description:
          'Konferensi daring nasional yang mempertemukan product designer, UX researcher, dan design system lead dari unicorn Indonesia dan global. Sesi live Q&A interaktif, portfolio review, dan rekaman materi seumur hidup.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1581291518857-4e27b48ff24e?auto=format&fit=crop&w=800&q=80',
      category: 'Seminar',
      eventDate: DateTime(2026, 12, 19, 10, 0),
      venue: 'Zoom Cloud Meetings',
      city: 'Online',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 21),
      isOnline: true,
      onlinePlatform: 'Zoom Cloud Meetings',
      meetingLink: 'https://zoom.us/j/veria-uiux-summit-2026',
      seatMapZones: const [], // Event Online: Tidak ada peta tempat duduk
      ticketCategories: [
        const TicketCategory(
          id: 'cat_uiux_1',
          name: 'Live Access Pass',
          price: 99000,
          totalStock: 500,
          soldCount: 160,
          description: 'Akses siaran langsung seluruh sesi webinar Zoom dan e-certificate resmi.',
        ),
        const TicketCategory(
          id: 'cat_uiux_2',
          name: 'Pro Pass + Recording',
          price: 249000,
          totalStock: 250,
          soldCount: 90,
          description: 'Termasuk rekaman video HD seumur hidup, slide presentasi, dan Figma template kit.',
        ),
      ],
    ),

    // ── event_12 ── Fullstack Flutter & Go Microservices Bootcamp (Online) ───
    // Foto: Layar programmer coding software di laptop dengan IDE dan code editor
    Event(
      id: 'event_12',
      title: 'Fullstack Flutter & Go Microservices',
      organizerName: 'DevAcademy Indonesia',
      description:
          'Intensive interactive online bootcamp 2 hari penuh. Membangun aplikasi enterprise dari frontend Flutter hingga backend microservices dengan Go, Docker, dan Kubernetes. Live coding dibimbing tech lead industri.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=800&q=80',
      category: 'Seminar',
      eventDate: DateTime(2026, 12, 26, 9, 0),
      venue: 'Google Meet & Discord Live',
      city: 'Online',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 22),
      isOnline: true,
      onlinePlatform: 'Google Meet',
      meetingLink: 'https://meet.google.com/ver-flutter-go',
      seatMapZones: const [], // Event Online: Bebas tanpa batas kursi fisik
      ticketCategories: [
        const TicketCategory(
          id: 'cat_flutter_1',
          name: 'Webinar Pass',
          price: 150000,
          totalStock: 300,
          soldCount: 125,
          description: 'Akses 2 hari live session Google Meet, source repository GitHub, dan sertifikat kelulusan.',
        ),
        const TicketCategory(
          id: 'cat_flutter_2',
          name: 'Mentorship Bundle',
          price: 499000,
          totalStock: 50,
          soldCount: 22,
          description: 'Termasuk code review personal, Discord VIP community, dan career coaching session.',
        ),
      ],
    ),

    // ── event_13 ── Virtual Indie Music Showcase (Online / YouTube Live) ──────
    // Foto: Musisi konser di studio broadcast streaming daring
    Event(
      id: 'event_13',
      title: 'Virtual Indie Music Showcase',
      organizerName: 'Digital Soundscape Records',
      description:
          'Konser musik daring multi-kamera 4K dengan tata suara Dolby Atmos. Menampilkan 5 band indie kenamaan tanah air yang disiarkan eksklusif langsung dari studio rekaman khusus ke layar gadget Anda di rumah.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1501612780327-45045538702b?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2026, 12, 28, 19, 30),
      venue: 'YouTube Live Private Stream',
      city: 'Online',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 23),
      isOnline: true,
      onlinePlatform: 'YouTube Live',
      meetingLink: 'https://youtube.com/live/veria-indie-showcase',
      seatMapZones: const [], // Event Online: Streaming langsung
      ticketCategories: [
        const TicketCategory(
          id: 'cat_virtualmusic_1',
          name: 'Stream Access',
          price: 45000,
          totalStock: 1000,
          soldCount: 420,
          description: 'Tautan privat siaran langsung kualitas 1080p60 dan live chat exclusive.',
        ),
        const TicketCategory(
          id: 'cat_virtualmusic_2',
          name: 'VIP Backstage Hangout',
          price: 150000,
          totalStock: 80,
          soldCount: 35,
          description: 'Termasuk akses sesi meet & greet virtual privat di Zoom bersama para musisi seusai konser.',
        ),
      ],
    ),

    // ── event_14 ── Makassar Sunset Jazz & Food Fiesta (Makassar - Musik) ──
    Event(
      id: 'event_14',
      title: 'Makassar Sunset Jazz & Food Fiesta',
      organizerName: 'Sulawesi Cultural & Jazz Society',
      description:
          'Perpaduan istimewa alunan musik jazz tepi pantai di Anjungan Pantai Losari dipadukan dengan ragam kuliner khas Sulawesi Selatan seperti Coto Makassar dan Konro Bakar.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2027, 1, 5, 16, 30),
      venue: 'Anjungan Pantai Losari',
      city: 'Makassar',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 20),
      seatMapLayout: SeatMapLayout.concert,
      seatMapZones: const [
        SeatMapZone(
          name: 'VIP Waterfront',
          color: Color(0xFF2563EB),
          left: 0.1,
          top: 0.2,
          width: 0.35,
          height: 0.5,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Festival Sunset',
          color: Color(0xFF16A34A),
          left: 0.55,
          top: 0.2,
          width: 0.35,
          height: 0.5,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_mks_1',
          name: 'Festival Sunset',
          price: 125000,
          totalStock: 300,
          soldCount: 110,
          description: 'Akses panggung musik dan voucher food festival Rp 25.000.',
        ),
        const TicketCategory(
          id: 'cat_mks_2',
          name: 'VIP Waterfront',
          price: 275000,
          totalStock: 80,
          soldCount: 45,
          description: 'Kursi beratap view sunset Losari, welcome drink, & exclusive merchandise.',
        ),
      ],
    ),

    // ── event_15 ── IKN Green Innovation & AI Summit (IKN Nusantara - Seminar) ──
    Event(
      id: 'event_15',
      title: 'IKN Green Innovation & AI Summit',
      organizerName: 'Otorita Ibu Kota Nusantara & Smart City Forum',
      description:
          'Konferensi teknologi dan pembangunan berkelanjutan terbesar di Nusantara Convention Hall, membahas implementasi smart forest city, energi hijau, dan kecerdasan buatan.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1511578314322-379afb476865?auto=format&fit=crop&w=800&q=80',
      category: 'Seminar',
      eventDate: DateTime(2026, 12, 12, 9, 0),
      venue: 'Nusantara International Convention Center',
      city: 'IKN Nusantara',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 21),
      seatMapLayout: SeatMapLayout.theater,
      seatMapZones: const [
        SeatMapZone(
          name: 'Plenary Front',
          color: Color(0xFF7C3AED),
          left: 0.15,
          top: 0.25,
          width: 0.7,
          height: 0.3,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Delegate Row',
          color: Color(0xFF0284C7),
          left: 0.15,
          top: 0.6,
          width: 0.7,
          height: 0.3,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_ikn_1',
          name: 'General Delegate',
          price: 350000,
          totalStock: 250,
          soldCount: 95,
          description: 'Akses seminar 2 hari, lunch buffet, sertifikat internasional, & seminar kit.',
        ),
        const TicketCategory(
          id: 'cat_ikn_2',
          name: 'VIP Networking Access',
          price: 750000,
          totalStock: 60,
          soldCount: 38,
          description: 'Akses sesi makan malam VIP bersama jajaran pimpinan OIKN dan speaker global.',
        ),
      ],
    ),

    // ── event_16 ── Festival Danau Sentani & Budaya Papua (Jayapura - Seni) ──
    Event(
      id: 'event_16',
      title: 'Festival Danau Sentani & Budaya Papua',
      organizerName: 'Dinas Kebudayaan Papua & Yayasan Seni Sentani',
      description:
          'Perayaan seni tradisi dan kebudayaan adat Papua di atas Danau Sentani. Saksikan tarian perang di atas perahu tradisional, kerajinan ukiran Asmat, dan pameran noken khas Papua.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1463592177119-bab2a00f3ccb?auto=format&fit=crop&w=800&q=80',
      category: 'Seni',
      eventDate: DateTime(2026, 12, 18, 10, 0),
      venue: 'Kawasan Danau Sentani, Khalkote',
      city: 'Jayapura',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 22),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: 'Tribun Utama',
          color: Color(0xFFD97706),
          left: 0.2,
          top: 0.2,
          width: 0.6,
          height: 0.5,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_jpr_1',
          name: 'Tiket Terusan Festival',
          price: 75000,
          totalStock: 500,
          soldCount: 160,
          description: 'Akses seluruh arena pertunjukan seni, pameran noken, dan atraksi perahu.',
        ),
      ],
    ),

    // ── event_17 ── Tour de Borneo: Balikpapan Coastal Cycling (Balikpapan - Olahraga) ──
    Event(
      id: 'event_17',
      title: 'Tour de Borneo: Balikpapan Coastal Cycling',
      organizerName: 'Borneo Cycling Community & ISSI Kaltim',
      description:
          'Gowes jelajah pesisir Teluk Balikpapan sejauh 70 kilometer dengan pemandangan jembatan laut dan perbukitan hijau Kalimantan Timur, didukung marshal profesional & tim medis komprehensif.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1787536802183-815fbc08ebac?auto=format&fit=crop&w=800&q=80',
      category: 'Olahraga',
      eventDate: DateTime(2026, 12, 20, 6, 0),
      venue: 'Lapangan Merdeka Balikpapan',
      city: 'Balikpapan',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 23),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: 'Peserta 70K Cycling',
          color: Color(0xFF2563EB),
          left: 0.22,
          top: 0.28,
          width: 0.56,
          height: 0.44,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_bpp_1',
          name: 'Peserta 70K Cycling',
          price: 250000,
          totalStock: 400,
          soldCount: 215,
          description: 'Termasuk jersey resmi eksklusif, medali finisher, timing chip, & refreshment.',
        ),
      ],
    ),

    // ── event_18 ── Ambon Manise Music Carnival (Ambon - Musik) ──
    Event(
      id: 'event_18',
      title: 'Ambon Manise Music Carnival',
      organizerName: 'Ambon City of Music Hub',
      description:
          'Pesta rakyat kota musik dunia versi UNESCO. Menampilkan orkestra suling bambu legendaris Maluku, paduan suara kontemporer, dan parade busana tenun khas kepulauan rempah.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1524368535928-5b5e00ddc76b?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2026, 12, 27, 18, 0),
      venue: 'Lapangan Merdeka Ambon',
      city: 'Ambon',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 24),
      seatMapLayout: SeatMapLayout.concert,
      seatMapZones: const [
        SeatMapZone(
          name: 'Area Panggung Utama',
          color: Color(0xFF2563EB),
          left: 0.15,
          top: 0.25,
          width: 0.7,
          height: 0.5,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_ambon_1',
          name: 'Presale Tiket Masuk',
          price: 50000,
          totalStock: 600,
          soldCount: 320,
          description: 'Akses karnaval parade musik dan seluruh stan pertunjukan rakyat.',
        ),
      ],
    ),

    // ── event_19 ── Sriwijaya Heritage Run 10K (Palembang - Olahraga) ──
    Event(
      id: 'event_19',
      title: 'Sriwijaya Heritage Run 10K',
      organizerName: 'Palembang Runners Association',
      description:
          'Lari maraton 10 kilometer melintasi kemegahan landmark Jembatan Ampera di atas Sungai Musi. Nikmati pemandangan matahari terbit kota pempek bersama ribuan pelari dari seantero negeri.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1461897104016-0b3b00cc81ee?auto=format&fit=crop&w=800&q=80',
      category: 'Olahraga',
      eventDate: DateTime(2027, 1, 10, 6, 0),
      venue: 'Plaza Benteng Kuto Besak & Jembatan Ampera',
      city: 'Palembang',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 24),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: 'Kategori 10K Umum',
          color: Color(0xFF16A34A),
          left: 0.22,
          top: 0.28,
          width: 0.56,
          height: 0.44,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_plm_1',
          name: 'Kategori 10K Umum',
          price: 185000,
          totalStock: 500,
          soldCount: 290,
          description: 'Termasuk nomor dada (BIB), jersey lari DRI-FIT, dan medali logam Ampera.',
        ),
      ],
    ),

    // ── event_20 ── Java Jazz Heritage & Symphonic Night (Semarang - Musik) ──
    Event(
      id: 'event_20',
      title: 'Semarang Old City Symphonic Jazz',
      organizerName: 'Kota Lama Cultural Preservation',
      description:
          'Malam simfoni megah berlatar arsitektur klasik Gereja Blenduk Kota Lama Semarang. Menghadirkan musisi jaz legendaris tanah air berkolaborasi dengan orkestra dawai klasik.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1465847899084-d164df4dedc6?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2027, 1, 17, 19, 0),
      venue: 'Taman Srigunting Kota Lama',
      city: 'Semarang',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 24),
      seatMapLayout: SeatMapLayout.theater,
      seatMapZones: const [
        SeatMapZone(
          name: 'Front Row Seats',
          color: Color(0xFF7C3AED),
          left: 0.2,
          top: 0.2,
          width: 0.6,
          height: 0.5,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_smg_1',
          name: 'VIP Heritage Seat',
          price: 200000,
          totalStock: 150,
          soldCount: 88,
          description: 'Kursi baris depan beratap, free beverage & program booklet eksklusif.',
        ),
      ],
    ),

    // ── event_21 ── Sasando Sunset Melodies (Kupang - Musik) ──
    Event(
      id: 'event_21',
      title: 'Sasando Sunset Melodies NTT',
      organizerName: 'Dinas Pariwisata & Ekonomi Kreatif NTT',
      description:
          'Petikan merdu alat musik tradisional Sasando dipadukan dengan senja eksotis di Pantai Lasiana Kupang. Turut dimeriahkan peragaan kain tenun ikat khas Nusa Tenggara Timur.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1466584820433-9ad1cc6798f3?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2027, 1, 24, 16, 30),
      venue: 'Pantai Lasiana Kupang',
      city: 'Kupang',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 25),
      seatMapLayout: SeatMapLayout.concert,
      seatMapZones: const [
        SeatMapZone(
          name: 'Festival Senja',
          color: Color(0xFF0284C7),
          left: 0.1,
          top: 0.2,
          width: 0.8,
          height: 0.5,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_kpg_1',
          name: 'Tiket Masuk & Kelapa Muda',
          price: 35000,
          totalStock: 300,
          soldCount: 95,
          description: 'Tiket arena pertunjukan sasando dan welcome drink kelapa muda segar.',
        ),
      ],
    ),

    // ── event_22 ── Aceh Indie & Acoustic Night (Banda Aceh - Musik) ──
    Event(
      id: 'event_22',
      title: 'Aceh Indie & Acoustic Night',
      organizerName: 'Serambi Nada Collective',
      description:
          'Malam konser akustik dan musik indie di jantung Kota Banda Aceh. Menghadirkan musisi lokal Aceh dan band indie nasional dalam suasana panggung teater yang hangat dan intim.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1520242739010-44e95bde329e?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2026, 12, 14, 19, 30),
      venue: 'Taman Budaya Aceh',
      city: 'Banda Aceh',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 26),
      seatMapLayout: SeatMapLayout.theater,
      seatMapZones: const [
        SeatMapZone(
          name: 'Reguler',
          color: Color(0xFF059669),
          left: 0.08,
          top: 0.22,
          width: 0.84,
          height: 0.34,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'VIP',
          color: Color(0xFFE8352A),
          left: 0.16,
          top: 0.59,
          width: 0.68,
          height: 0.22,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_aceh_1',
          name: 'Reguler',
          price: 85000,
          totalStock: 250,
          soldCount: 110,
          description: 'Kursi teater reguler dengan pandangan langsung ke panggung.',
        ),
        const TicketCategory(
          id: 'cat_aceh_2',
          name: 'VIP',
          price: 175000,
          totalStock: 60,
          soldCount: 28,
          description: 'Kursi baris depan dan sesi meet & greet akustik.',
        ),
      ],
    ),

    // ── event_23 ── Manado Waterfront Jazz Festival (Manado - Musik) ──
    Event(
      id: 'event_23',
      title: 'Manado Waterfront Jazz Festival',
      organizerName: 'Sulut Jazz Harmony',
      description:
          'Festival jazz tepi pantai di Kawasan Megamas Manado. Menikmati alunan saksofon, brass section, dan musisi jazz ternama dengan latar matahari terbenam Teluk Manado.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1709586354061-9216d4c677c6?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2026, 12, 19, 17, 0),
      venue: 'Kawasan Megamas Waterfront Manado',
      city: 'Manado',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 27),
      seatMapLayout: SeatMapLayout.concert,
      seatMapZones: const [
        SeatMapZone(
          name: 'Festival',
          color: Color(0xFF64748B),
          left: 0.08,
          top: 0.22,
          width: 0.54,
          height: 0.50,
        ),
        SeatMapZone(
          name: 'VIP Lounge',
          color: Color(0xFF2563EB),
          left: 0.66,
          top: 0.22,
          width: 0.26,
          height: 0.50,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_mnd_1',
          name: 'Festival',
          price: 120000,
          totalStock: 400,
          soldCount: 185,
          description: 'Akses area festival berdiri di tepi pantai.',
        ),
        const TicketCategory(
          id: 'cat_mnd_2',
          name: 'VIP Lounge',
          price: 300000,
          totalStock: 80,
          soldCount: 34,
          description: 'Area duduk VIP menghadap panggung utama dan welcome drink.',
        ),
      ],
    ),

    // ── event_24 ── Pontianak Khatulistiwa Soundfest (Pontianak - Musik) ──
    Event(
      id: 'event_24',
      title: 'Pontianak Khatulistiwa Soundfest',
      organizerName: 'Borneo Sound Entertainment',
      description:
          'Konser musik pop, rock, dan elektronik terbesar di Kalimantan Barat. Menghadirkan tata panggung megah, pertunjukan visual LED, dan bintang tamu papan atas.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1701506516420-3ef4b27413c9?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2026, 12, 26, 18, 30),
      venue: 'Stadion Sultan Syarif Abdurrahman',
      city: 'Pontianak',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 28),
      seatMapLayout: SeatMapLayout.concert,
      seatMapZones: const [
        SeatMapZone(
          name: 'Festival',
          color: Color(0xFF16A34A),
          left: 0.10,
          top: 0.20,
          width: 0.50,
          height: 0.52,
        ),
        SeatMapZone(
          name: 'VIP',
          color: Color(0xFFE8352A),
          left: 0.64,
          top: 0.20,
          width: 0.26,
          height: 0.52,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_ptk_1',
          name: 'Festival',
          price: 150000,
          totalStock: 600,
          soldCount: 290,
          description: 'Akses area festival utama di depan panggung.',
        ),
        const TicketCategory(
          id: 'cat_ptk_2',
          name: 'VIP',
          price: 350000,
          totalStock: 100,
          soldCount: 42,
          description: 'Jalur masuk prioritas dan tribun VIP beratap.',
        ),
      ],
    ),

    // ── event_25 ── Banjarmasin Riverbeat Concert (Banjarmasin - Musik) ──
    Event(
      id: 'event_25',
      title: 'Banjarmasin Riverbeat Concert',
      organizerName: 'Banua Music Production',
      description:
          'Konser musik modern berpadu nuansa tepi Sungai Martapura. Menampilkan deretan grup band tanah air dan kolaborasi musisi muda Kalimantan Selatan.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1450044804117-534ccd6e6a3a?auto=format&fit=crop&w=800&q=80',
      category: 'Musik',
      eventDate: DateTime(2027, 1, 9, 19, 0),
      venue: 'Siring Tendean Riverside Stage',
      city: 'Banjarmasin',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 29),
      seatMapLayout: SeatMapLayout.concert,
      seatMapZones: const [
        SeatMapZone(
          name: 'Reguler',
          color: Color(0xFF64748B),
          left: 0.08,
          top: 0.22,
          width: 0.54,
          height: 0.48,
        ),
        SeatMapZone(
          name: 'VIP',
          color: Color(0xFF2563EB),
          left: 0.66,
          top: 0.22,
          width: 0.26,
          height: 0.48,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_bjm_1',
          name: 'Reguler',
          price: 95000,
          totalStock: 450,
          soldCount: 160,
          description: 'Tiket masuk area konser terbuka Siring Tendean.',
        ),
        const TicketCategory(
          id: 'cat_bjm_2',
          name: 'VIP',
          price: 225000,
          totalStock: 90,
          soldCount: 31,
          description: 'Area viewing deck VIP di tepi sungai dan merchandise.',
        ),
      ],
    ),

    // ── event_26 ── Aceh Coastal Half Marathon (Banda Aceh - Olahraga) ──
    Event(
      id: 'event_26',
      title: 'Aceh Coastal Half Marathon',
      organizerName: 'Aceh Runners Community',
      description:
          'Ajang lari jarak menengah dan half marathon menyusuri garis pantai Ulee Lheue yang indah. Dilengkapi water station, tim medis, dan medali finisher eksklusif.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1582893523490-dd68ebc7884e?auto=format&fit=crop&w=800&q=80',
      category: 'Olahraga',
      eventDate: DateTime(2027, 1, 17, 6, 0),
      venue: 'Stadion Harapan Bangsa & Pantai Ulee Lheue',
      city: 'Banda Aceh',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 10, 30),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: '21K Half Marathon',
          color: Color(0xFFE8352A),
          left: 0.25,
          top: 0.22,
          width: 0.50,
          height: 0.24,
        ),
        SeatMapZone(
          name: '10K Coastal Run',
          color: Color(0xFF16A34A),
          left: 0.25,
          top: 0.52,
          width: 0.50,
          height: 0.24,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_acehrun_1',
          name: '10K Coastal Run',
          price: 160000,
          totalStock: 400,
          soldCount: 195,
          description: 'Race pack, jersey resmi, timing chip, dan medali 10K.',
        ),
        const TicketCategory(
          id: 'cat_acehrun_2',
          name: '21K Half Marathon',
          price: 260000,
          totalStock: 250,
          soldCount: 112,
          description: 'Race pack lengkap, timing chip, dan medali 21K.',
        ),
      ],
    ),

    // ── event_27 ── Borneo Basketball Cup Banjarmasin (Banjarmasin - Olahraga) ──
    Event(
      id: 'event_27',
      title: 'Borneo Basketball Cup Banjarmasin',
      organizerName: 'Perbasi Kalsel & Banua Sports',
      description:
          'Turnamen basket antar klub dan kampus se-Kalimantan di GOR Hasanuddin HM. Saksikan pertandingan semifinal hingga grand final penuh aksi slam dunk dan three-point shootout.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1607584222914-e9921c8d7651?auto=format&fit=crop&w=800&q=80',
      category: 'Olahraga',
      eventDate: DateTime(2026, 12, 21, 15, 0),
      venue: 'GOR Hasanuddin HM Banjarmasin',
      city: 'Banjarmasin',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 1),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: 'Tribun Utara/Selatan',
          color: Color(0xFF64748B),
          left: 0.14,
          top: 0.18,
          width: 0.72,
          height: 0.24,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Courtside VIP',
          color: Color(0xFFE8352A),
          left: 0.18,
          top: 0.56,
          width: 0.64,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_bb_1',
          name: 'Tribun Utara/Selatan',
          price: 60000,
          totalStock: 500,
          soldCount: 240,
          description: 'Kursi tribun reguler untuk seluruh pertandingan hari itu.',
        ),
        const TicketCategory(
          id: 'cat_bb_2',
          name: 'Courtside VIP',
          price: 180000,
          totalStock: 80,
          soldCount: 45,
          description: 'Kursi tepat di pinggir lapangan basket.',
        ),
      ],
    ),

    // ── event_28 ── Manado Coral Reef Triathlon (Manado - Olahraga) ──
    Event(
      id: 'event_28',
      title: 'Manado Coral Reef Triathlon',
      organizerName: 'North Sulawesi Multisport',
      description:
          'Kompetisi triathlon renang laut jernih, balap sepeda pesisir, dan lari 5K/10K di Manado. Terbuka untuk atlet individu maupun kategori estafet.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1430232324554-8f4aebd06683?auto=format&fit=crop&w=800&q=80',
      category: 'Olahraga',
      eventDate: DateTime(2027, 1, 23, 6, 30),
      venue: 'Area Olahraga Pantai Malalayang',
      city: 'Manado',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 2),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: 'Sprint Triathlon',
          color: Color(0xFF0284C7),
          left: 0.22,
          top: 0.24,
          width: 0.56,
          height: 0.24,
        ),
        SeatMapZone(
          name: 'Olympic Distance',
          color: Color(0xFFE8352A),
          left: 0.22,
          top: 0.54,
          width: 0.56,
          height: 0.24,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_tri_1',
          name: 'Sprint Triathlon',
          price: 350000,
          totalStock: 200,
          soldCount: 88,
          description: 'Renang 750m, sepeda 20K, lari 5K. Termasuk race kit & medali.',
        ),
        const TicketCategory(
          id: 'cat_tri_2',
          name: 'Olympic Distance',
          price: 550000,
          totalStock: 120,
          soldCount: 54,
          description: 'Renang 1.5K, sepeda 40K, lari 10K. Termasuk timing chip & jersey.',
        ),
      ],
    ),

    // ── event_29 ── Jakarta Night Glow Run 10K (Jakarta - Olahraga) ──
    Event(
      id: 'event_29',
      title: 'Jakarta Night Glow Run 10K',
      organizerName: 'Metro Sportainment',
      description:
          'Pengalaman lari malam spektakuler dengan gelang neon, instalasi lampu UV di sepanjang lintasan lingkar GBK, dan after-party DJ set di garis finis.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1667917796427-cd415f49ba89?auto=format&fit=crop&w=800&q=80',
      category: 'Olahraga',
      eventDate: DateTime(2026, 12, 18, 19, 30),
      venue: 'Plaza Timur Gelora Bung Karno',
      city: 'Jakarta',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 3),
      seatMapLayout: SeatMapLayout.stadium,
      seatMapZones: const [
        SeatMapZone(
          name: '5K Glow Fun Run',
          color: Color(0xFF16A34A),
          left: 0.24,
          top: 0.22,
          width: 0.52,
          height: 0.24,
        ),
        SeatMapZone(
          name: '10K Night Race',
          color: Color(0xFF7C3AED),
          left: 0.24,
          top: 0.54,
          width: 0.52,
          height: 0.24,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_ngr_1',
          name: '5K Glow Fun Run',
          price: 185000,
          totalStock: 600,
          soldCount: 410,
          description: 'Jersey glow-in-the-dark, LED wristband, dan medali.',
        ),
        const TicketCategory(
          id: 'cat_ngr_2',
          name: '10K Night Race',
          price: 250000,
          totalStock: 400,
          soldCount: 270,
          description: 'Jersey, timing chip, LED kit, dan medali finisher.',
        ),
      ],
    ),

    // ── event_30 ── Pontianak Digital Startup & UMKM Forum (Pontianak - Seminar) ──
    Event(
      id: 'event_30',
      title: 'Pontianak Digital Startup & UMKM Forum',
      organizerName: 'Kalbar Digital Hub',
      description:
          'Forum bisnis dan teknologi untuk pelaku UMKM, pendiri startup, dan kreator digital di Kalimantan Barat. Membahas pemasaran digital, pembayaran QRIS, dan ekspansi pasar.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1542744173-8e7e53415bb0?auto=format&fit=crop&w=800&q=80',
      category: 'Seminar',
      eventDate: DateTime(2026, 12, 16, 9, 0),
      venue: 'Qubu Resort Convention Hall',
      city: 'Pontianak',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 4),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Peserta Reguler',
          color: Color(0xFF2563EB),
          left: 0.08,
          top: 0.20,
          width: 0.84,
          height: 0.34,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'VIP Networking',
          color: Color(0xFFE8352A),
          left: 0.16,
          top: 0.58,
          width: 0.68,
          height: 0.22,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_ptksem_1',
          name: 'Peserta Reguler',
          price: 75000,
          totalStock: 250,
          soldCount: 115,
          description: 'Akses seluruh sesi seminar, coffee break, dan e-sertifikat.',
        ),
        const TicketCategory(
          id: 'cat_ptksem_2',
          name: 'VIP Networking',
          price: 200000,
          totalStock: 50,
          soldCount: 22,
          description: 'Kursi depan, makan siang bersama pembicara, dan sesi mentoring.',
        ),
      ],
    ),

    // ── event_31 ── Yogyakarta Creative Economy Summit (Yogyakarta - Seminar) ──
    Event(
      id: 'event_31',
      title: 'Yogyakarta Creative Economy Summit',
      organizerName: 'Jogja Creative Alliance',
      description:
          'Konferensi ekonomi kreatif yang mengupas tren desain, animasi, gim indie, dan brand lokal Yogyakarta agar mampu menembus pasar global.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1582192730841-2a682d7375f9?auto=format&fit=crop&w=800&q=80',
      category: 'Seminar',
      eventDate: DateTime(2026, 12, 22, 9, 30),
      venue: 'Grha Sabha Pramana UGM',
      city: 'Yogyakarta',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 5),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Mahasiswa',
          color: Color(0xFF16A34A),
          left: 0.08,
          top: 0.20,
          width: 0.84,
          height: 0.30,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Profesional',
          color: Color(0xFF2563EB),
          left: 0.14,
          top: 0.54,
          width: 0.72,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_jogsem_1',
          name: 'Mahasiswa',
          price: 50000,
          totalStock: 300,
          soldCount: 190,
          description: 'Tiket khusus pelajar/mahasiswa dengan e-sertifikat.',
        ),
        const TicketCategory(
          id: 'cat_jogsem_2',
          name: 'Profesional',
          price: 150000,
          totalStock: 150,
          soldCount: 68,
          description: 'Akses penuh konferensi dan ruang business matching.',
        ),
      ],
    ),

    // ── event_32 ── Semarang FinTech & Cloud Conference (Semarang - Seminar) ──
    Event(
      id: 'event_32',
      title: 'Semarang FinTech & Cloud Conference',
      organizerName: 'Jateng Tech Leaders',
      description:
          'Seminar arsitektur cloud, keamanan siber perbankan digital, dan implementasi AI skala enterprise bersama CTO dan engineer senior.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1762968274962-20c12e6e8ecd?auto=format&fit=crop&w=800&q=80',
      category: 'Seminar',
      eventDate: DateTime(2027, 1, 14, 9, 0),
      venue: 'Padma Hotel Convention Semarang',
      city: 'Semarang',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 6),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Standard Pass',
          color: Color(0xFF64748B),
          left: 0.08,
          top: 0.20,
          width: 0.84,
          height: 0.32,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Executive Pass',
          color: Color(0xFFE8352A),
          left: 0.16,
          top: 0.56,
          width: 0.68,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_smgsem_1',
          name: 'Standard Pass',
          price: 250000,
          totalStock: 200,
          soldCount: 75,
          description: 'Akses seluruh talkshow, coffee break, dan sertifikat.',
        ),
        const TicketCategory(
          id: 'cat_smgsem_2',
          name: 'Executive Pass',
          price: 550000,
          totalStock: 60,
          soldCount: 24,
          description: 'Baris depan, makan siang eksklusif, dan workshop lab.',
        ),
      ],
    ),

    // ── event_33 ── Makassar Maritime Tech & AI Expo (Makassar - Seminar) ──
    Event(
      id: 'event_33',
      title: 'Makassar Maritime Tech & AI Expo',
      organizerName: 'Celebes Innovation Network',
      description:
          'Konferensi dan lokakarya teknologi maritim, logistik pintar, dan otomasi berbasis AI untuk kawasan Indonesia Timur.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1543876140-dc6979975b25?auto=format&fit=crop&w=800&q=80',
      category: 'Seminar',
      eventDate: DateTime(2027, 1, 21, 9, 0),
      venue: 'Four Points Convention Hall Makassar',
      city: 'Makassar',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 7),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Umum',
          color: Color(0xFF059669),
          left: 0.08,
          top: 0.20,
          width: 0.84,
          height: 0.32,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'VIP Delegate',
          color: Color(0xFF2563EB),
          left: 0.16,
          top: 0.56,
          width: 0.68,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_mkssem_1',
          name: 'Umum',
          price: 100000,
          totalStock: 300,
          soldCount: 130,
          description: 'Akses seminar utama dan area pameran inovasi.',
        ),
        const TicketCategory(
          id: 'cat_mkssem_2',
          name: 'VIP Delegate',
          price: 300000,
          totalStock: 70,
          soldCount: 29,
          description: 'Akses VIP lounge, networking dinner, dan materi eksklusif.',
        ),
      ],
    ),

    // ── event_34 ── Bali Contemporary Art & Sculpture Week (Bali - Seni) ──
    Event(
      id: 'event_34',
      title: 'Bali Contemporary Art & Sculpture Week',
      organizerName: 'Ubud Art Collective',
      description:
          'Pekan pameran seni rupa kontemporer, patung kayu & perunggu, serta instalasi cahaya interaktif karya perupa Bali dan mancanegara.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1460661419201-fd4cecdf8a8b?auto=format&fit=crop&w=800&q=80',
      category: 'Seni',
      eventDate: DateTime(2026, 12, 15, 10, 0),
      venue: 'ARMA Museum & Cultural Center Ubud',
      city: 'Bali',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 8),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Galeri Harian',
          color: Color(0xFF7C3AED),
          left: 0.08,
          top: 0.22,
          width: 0.84,
          height: 0.30,
        ),
        SeatMapZone(
          name: 'VIP Kurator Tour',
          color: Color(0xFFE8352A),
          left: 0.18,
          top: 0.56,
          width: 0.64,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_baliart_1',
          name: 'Galeri Harian',
          price: 90000,
          totalStock: 350,
          soldCount: 160,
          description: 'Tiket masuk harian seluruh ruang pameran dan taman patung.',
        ),
        const TicketCategory(
          id: 'cat_baliart_2',
          name: 'VIP Kurator Tour',
          price: 250000,
          totalStock: 50,
          soldCount: 18,
          description: 'Tur eksklusif bersama kurator dan workshop melukis.',
        ),
      ],
    ),

    // ── event_35 ── Bandung Theater & Performing Arts Gala (Bandung - Seni) ──
    Event(
      id: 'event_35',
      title: 'Bandung Theater & Performing Arts Gala',
      organizerName: 'Komunitas Teater Pasundan',
      description:
          'Pementasan drama musikal dan seni tari kontemporer di Gedung Kesenian Rumentang Siang. Memadukan tata lampu dramatis, musik live, dan koreografi modern.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1747324071776-79f705d574f6?auto=format&fit=crop&w=800&q=80',
      category: 'Seni',
      eventDate: DateTime(2026, 12, 23, 19, 30),
      venue: 'Gedung Kesenian Rumentang Siang',
      city: 'Bandung',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 9),
      seatMapLayout: SeatMapLayout.theater,
      seatMapZones: const [
        SeatMapZone(
          name: 'Balkon',
          color: Color(0xFF64748B),
          left: 0.10,
          top: 0.20,
          width: 0.80,
          height: 0.26,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'Orkestra VIP',
          color: Color(0xFFE8352A),
          left: 0.14,
          top: 0.52,
          width: 0.72,
          height: 0.28,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_bdgtheater_1',
          name: 'Balkon',
          price: 110000,
          totalStock: 180,
          soldCount: 85,
          description: 'Kursi teater lantai balkon dengan pandangan menyeluruh.',
        ),
        const TicketCategory(
          id: 'cat_bdgtheater_2',
          name: 'Orkestra VIP',
          price: 240000,
          totalStock: 80,
          soldCount: 39,
          description: 'Kursi baris depan lantai utama dekat panggung.',
        ),
      ],
    ),

    // ── event_36 ── Surabaya Batik & Heritage Exhibition (Surabaya - Seni) ──
    Event(
      id: 'event_36',
      title: 'Surabaya Batik & Heritage Exhibition',
      organizerName: 'Jatim Heritage Guild',
      description:
          'Pameran wastra batik pesisir Jawa Timur, peragaan busana etnik modern, dan lokakarya membatik tulis langsung bersama para pengrajin master.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1766289496802-6a8b6977ca55?auto=format&fit=crop&w=800&q=80',
      category: 'Seni',
      eventDate: DateTime(2027, 1, 11, 10, 0),
      venue: 'Balai Pemuda & Alun-Alun Surabaya',
      city: 'Surabaya',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 10),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Pameran Umum',
          color: Color(0xFF059669),
          left: 0.08,
          top: 0.22,
          width: 0.84,
          height: 0.30,
        ),
        SeatMapZone(
          name: 'Workshop Membatik',
          color: Color(0xFF2563EB),
          left: 0.16,
          top: 0.56,
          width: 0.68,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_sbybatik_1',
          name: 'Pameran Umum',
          price: 45000,
          totalStock: 400,
          soldCount: 140,
          description: 'Akses galeri batik dan panggung peragaan busana.',
        ),
        const TicketCategory(
          id: 'cat_sbybatik_2',
          name: 'Workshop Membatik',
          price: 135000,
          totalStock: 60,
          soldCount: 25,
          description: 'Termasuk kain mori, canting, dan hasil karya dibawa pulang.',
        ),
      ],
    ),

    // ── event_37 ── Palembang Songket & Cultural Night (Palembang - Seni) ──
    Event(
      id: 'event_37',
      title: 'Palembang Songket & Cultural Night',
      organizerName: 'Sriwijaya Art & Culture',
      description:
          'Malam pagelaran seni tari Gending Sriwijaya, parade tenun songket emas Palembang, dan pertunjukan musik tradisional khas Sumatra Selatan.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1781015878201-39ac42b018d5?auto=format&fit=crop&w=800&q=80',
      category: 'Seni',
      eventDate: DateTime(2027, 1, 18, 19, 0),
      venue: 'Gedung Kesenian Palembang',
      city: 'Palembang',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 11),
      seatMapLayout: SeatMapLayout.theater,
      seatMapZones: const [
        SeatMapZone(
          name: 'Reguler',
          color: Color(0xFF64748B),
          left: 0.10,
          top: 0.22,
          width: 0.80,
          height: 0.28,
          isSeated: true,
        ),
        SeatMapZone(
          name: 'VIP Budaya',
          color: Color(0xFFE8352A),
          left: 0.16,
          top: 0.54,
          width: 0.68,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_plmart_1',
          name: 'Reguler',
          price: 65000,
          totalStock: 250,
          soldCount: 95,
          description: 'Kursi pertunjukan tari dan musik tradisional.',
        ),
        const TicketCategory(
          id: 'cat_plmart_2',
          name: 'VIP Budaya',
          price: 160000,
          totalStock: 60,
          soldCount: 24,
          description: 'Kursi baris depan dan suvenir kain tenun mini.',
        ),
      ],
    ),

    // ── event_38 ── Jakarta Pop Culture & Esports Expo (Jakarta - Lainnya) ──
    Event(
      id: 'event_38',
      title: 'Jakarta Pop Culture & Esports Expo',
      organizerName: 'Nusantara Geek & Esports',
      description:
          'Ekspo budaya pop, turnamen esports komunitas, kompetisi cosplay berhadiah puluhan juta, dan artist alley dengan ratusan ilustrator lokal.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1538481199705-c710c4e965fc?auto=format&fit=crop&w=800&q=80',
      category: 'Lainnya',
      eventDate: DateTime(2026, 12, 20, 10, 0),
      venue: 'Jakarta Convention Center (JCC) Hall B',
      city: 'Jakarta',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 12),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Daily Pass',
          color: Color(0xFF7C3AED),
          left: 0.08,
          top: 0.20,
          width: 0.84,
          height: 0.32,
        ),
        SeatMapZone(
          name: 'VIP Fast Track',
          color: Color(0xFFE8352A),
          left: 0.18,
          top: 0.56,
          width: 0.64,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_jktpop_1',
          name: 'Daily Pass',
          price: 95000,
          totalStock: 800,
          soldCount: 520,
          description: 'Akses penuh arena pameran, panggung cosplay, dan turnamen.',
        ),
        const TicketCategory(
          id: 'cat_jktpop_2',
          name: 'VIP Fast Track',
          price: 250000,
          totalStock: 120,
          soldCount: 68,
          description: 'Jalur masuk cepat, kursi arena esports, dan goodie bag.',
        ),
      ],
    ),

    // ── event_39 ── Lombok Street Food & Night Market Fest (Lombok - Lainnya) ──
    Event(
      id: 'event_39',
      title: 'Lombok Street Food & Night Market Fest',
      organizerName: 'Senggigi Culinary Hub',
      description:
          'Pasar malam kuliner terbesar di Lombok dengan lebih dari 70 tenant jajanan khas Sasak, seafood bakar, pertunjukan api, dan live music santai.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1552993873-0dd1110e025f?auto=format&fit=crop&w=800&q=80',
      category: 'Lainnya',
      eventDate: DateTime(2026, 12, 28, 17, 0),
      venue: 'Lapangan Senggigi Lombok Barat',
      city: 'Lombok',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 13),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Tiket Masuk + Voucher',
          color: Color(0xFF16A34A),
          left: 0.14,
          top: 0.24,
          width: 0.72,
          height: 0.48,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_lmb_food_1',
          name: 'Tiket Masuk + Voucher',
          price: 40000,
          totalStock: 700,
          soldCount: 310,
          description: 'Sudah termasuk voucher jajan senilai Rp25.000 di semua tenant.',
        ),
      ],
    ),

    // ── event_40 ── IKN Nusantara Green Community Carnival (IKN Nusantara - Lainnya) ──
    Event(
      id: 'event_40',
      title: 'IKN Nusantara Green Community Carnival',
      organizerName: 'Nusantara Eco Movement',
      description:
          'Karnaval komunitas ramah lingkungan di kawasan Ibu Kota Nusantara. Berisi bazar produk daur ulang, lokakarya berkebun urban, wahana keluarga, dan parade lampion malam.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1533105079780-92b9be482077?auto=format&fit=crop&w=800&q=80',
      category: 'Lainnya',
      eventDate: DateTime(2027, 1, 15, 15, 0),
      venue: 'Taman Kusuma Bangsa IKN Nusantara',
      city: 'IKN Nusantara',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 14),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Tiket Keluarga',
          color: Color(0xFF059669),
          left: 0.14,
          top: 0.24,
          width: 0.72,
          height: 0.48,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_ikn_carnival_1',
          name: 'Tiket Keluarga',
          price: 55000,
          totalStock: 500,
          soldCount: 175,
          description: 'Akses karnaval, area piknik hijau, dan bibit tanaman gratis.',
        ),
      ],
    ),

    // ── event_41 ── Medan Coffee & Roastery Festival (Medan - Lainnya) ──
    Event(
      id: 'event_41',
      title: 'Medan Coffee & Roastery Festival',
      organizerName: 'Sumatra Specialty Coffee Guild',
      description:
          'Festival kopi spesialti Sumatra Utara: cupping session kopi Mandailing & Sidikalang, kompetisi latte art, dan pasar biji kopi dari puluhan roastery independen.',
      thumbnailUrl:
          'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&w=800&q=80',
      category: 'Lainnya',
      eventDate: DateTime(2027, 1, 25, 10, 0),
      venue: 'Centre Point Atrium & Hall Medan',
      city: 'Medan',
      panitiaUids: [],
      isActive: true,
      createdAt: DateTime(2026, 11, 15),
      seatMapLayout: SeatMapLayout.conference,
      seatMapZones: const [
        SeatMapZone(
          name: 'Coffee Tasting Pass',
          color: Color(0xFF92400E),
          left: 0.12,
          top: 0.22,
          width: 0.76,
          height: 0.30,
        ),
        SeatMapZone(
          name: 'Barista Class VIP',
          color: Color(0xFFE8352A),
          left: 0.18,
          top: 0.56,
          width: 0.64,
          height: 0.24,
          isSeated: true,
        ),
      ],
      ticketCategories: [
        const TicketCategory(
          id: 'cat_mdn_coffee_1',
          name: 'Coffee Tasting Pass',
          price: 50000,
          totalStock: 400,
          soldCount: 190,
          description: 'Gratis 4 kupon cicip kopi di tenant roastery pilihan.',
        ),
        const TicketCategory(
          id: 'cat_mdn_coffee_2',
          name: 'Barista Class VIP',
          price: 175000,
          totalStock: 45,
          soldCount: 21,
          description: 'Sesi manual brew & latte art langsung bersama juara barista.',
        ),
      ],
    ),
  ];
}
