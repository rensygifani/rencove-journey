import 'package:flutter_test/flutter_test.dart';
import 'package:rencove_journey/logic/planner.dart';

void main() {
  group('format', () {
    test('formatRupiah memberi pemisah ribuan', () {
      expect(formatRupiah(100000000), 'Rp 100.000.000');
      expect(formatRupiah(2500000), 'Rp 2.500.000');
      expect(formatRupiah(0), 'Rp 0');
    });

    test('shortRupiah memakai jt dan M', () {
      expect(shortRupiah(100000000), 'Rp100 jt');
      expect(shortRupiah(2500000), 'Rp2,5 jt');
      expect(shortRupiah(1500000000), 'Rp1,5 M');
    });

    test('formatTanggal', () {
      expect(formatTanggal(DateTime(2027, 10, 20)), '20 Okt 2027');
    });
  });

  group('hitung mundur', () {
    test('daysUntil menghitung selisih hari', () {
      expect(daysUntil(DateTime(2027, 10, 20), DateTime(2027, 6, 22)), 120);
      expect(daysUntil(DateTime(2027, 6, 22), DateTime(2027, 6, 22)), 0);
    });

    test('countdownLabel', () {
      expect(countdownLabel(120), 'H-120');
      expect(countdownLabel(0), 'Hari-H');
      expect(countdownLabel(-2), 'H+2');
    });
  });

  group('tahap dan checklist', () {
    test('total item 51 sesuai desain', () {
      expect(totalItems(), 51);
      expect(kStages.length, 5);
      expect(kStages.first.title, 'Persiapan Lamaran');
    });

    test('progres dan tahap aktif', () {
      final done = <String>{'lamaran-0', 'lamaran-1'};
      expect(doneCount(done), 2);
      expect(overallProgress(done), closeTo(2 / 51, 1e-9));
      expect(activeStageIndex(done), 0);
    });

    test('tahap aktif berpindah saat tahap selesai', () {
      final lamaran = kStages.first;
      final done = <String>{
        for (var i = 0; i < lamaran.items.length; i++) itemId(lamaran, i),
      };
      expect(stageDone(lamaran, done), lamaran.items.length);
      expect(activeStageIndex(done), 1);
    });

    test('rentang tanggal tahap', () {
      final wedding = DateTime(2027, 10, 20);
      expect(stageRange(kStages.first, wedding), 'Jun - Agu 2027');
    });
  });

  group('dokumen dan tabungan', () {
    test('12 dokumen', () => expect(kDocs.length, 12));

    test('setoranTersisa membulatkan ke atas', () {
      expect(setoranTersisa(32000000, 2500000), 13);
      expect(setoranTersisa(0, 2500000), 0);
      expect(setoranTersisa(1000000, 0), 0);
    });
  });
}
