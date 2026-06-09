const connectDB = require('../../lib/db');
const { Submission, Assignment } = require('../../lib/models');
const { setCors, authenticate } = require('../../lib/middleware');

module.exports = async (req, res) => {
  setCors(res);

  if (req.method === 'OPTIONS') return res.status(200).end();

  try {
    await connectDB();
    const user = await authenticate(req, res);
    if (!user) return;

    if (req.method === 'GET') {
      const { assignment } = req.query;
      const query = {};
      if (assignment) query.assignment = assignment;

      // Jika mahasiswa, hanya bisa lihat submission miliknya
      if (user.role === 'mahasiswa') {
        query.mahasiswa = user._id;
      }

      const submissions = await Submission.find(query)
        .populate('mahasiswa', 'nama npm')
        .populate('assignment', 'judul')
        .sort({ submitted_at: -1 });

      return res.status(200).json({ success: true, data: submissions });
    }

    if (req.method === 'POST') {
      if (user.role !== 'mahasiswa') {
        return res.status(403).json({ success: false, message: 'Hanya mahasiswa yang dapat mengumpulkan tugas' });
      }

      const { assignment, file_url, catatan } = req.body;
      
      if (!assignment || !file_url) {
        return res.status(400).json({ success: false, message: 'Assignment ID dan URL File wajib diisi' });
      }

      // Cek apakah assignment exist
      const assign = await Assignment.findById(assignment);
      if (!assign) {
         return res.status(404).json({ success: false, message: 'Tugas tidak ditemukan' });
      }

      // Cek apakah sudah pernah submit
      let submission = await Submission.findOne({ assignment, mahasiswa: user._id });
      
      let status = 'submitted';
      if (assign.deadline && new Date(assign.deadline) < new Date()) {
         status = 'late';
      }

      if (submission) {
        // Update submission
        submission.file_url = file_url;
        submission.catatan = catatan;
        submission.status = status;
        submission.submitted_at = new Date();
        await submission.save();
        return res.status(200).json({ success: true, data: submission, message: 'Tugas berhasil diperbarui' });
      } else {
        // Create new submission
        submission = new Submission({
          assignment,
          mahasiswa: user._id,
          file_url,
          catatan,
          status,
        });
        await submission.save();
        return res.status(201).json({ success: true, data: submission, message: 'Tugas berhasil dikumpulkan' });
      }
    }

    return res.status(405).json({ success: false, message: 'Method not allowed' });

  } catch (error) {
    console.error('Submissions error:', error);
    return res.status(500).json({ success: false, message: 'Terjadi kesalahan server' });
  }
};
