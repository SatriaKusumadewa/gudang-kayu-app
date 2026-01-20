import { Wood } from "../models/Wood.js";

// ================= CREATE =================
export const createWood = async (req, res) => {
  try {
    const { code, name, type, unit } = req.body;

    // Cek kode unik
    const exist = await Wood.findOne({ code });
    if (exist) {
      return res.status(400).json({
        success: false,
        message: "Code sudah digunakan",
      });
    }

    const wood = await Wood.create({
      code,
      name,
      type,
      unit,
    });

    res.status(201).json({
      success: true,
      data: wood,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// ================= READ ALL =================
// export const getWoods = async (req, res) => {
//   try {
//     const woods = await Wood.find().sort({ createdAt: -1 });

//     res.status(200).json({
//       success: true,
//       data: woods,
//     });
//   } catch (error) {
//     res.status(500).json({
//       success: false,
//       message: error.message,
//     });
//   }
// };

export const getWoods = async (req, res) => {
  try {
    const woods = await Wood.find({});

    console.log("TOTAL DATA:", woods.length);
    console.log("DATA:", woods);

    res.json({
      total: woods.length,
      data: woods,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};


// ================= READ BY ID =================
export const getWoodById = async (req, res) => {
  try {
    const wood = await Wood.findById(req.params.id);

    if (!wood) {
      return res.status(404).json({
        success: false,
        message: "Data tidak ditemukan",
      });
    }

    res.status(200).json({
      success: true,
      data: wood,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// ================= UPDATE =================
export const updateWood = async (req, res) => {
  try {
    const { code, name, type, unit } = req.body;

    // Cek code duplikat (kecuali dirinya sendiri)
    if (code) {
      const exist = await Wood.findOne({
        code,
        _id: { $ne: req.params.id },
      });

      if (exist) {
        return res.status(400).json({
          success: false,
          message: "Code sudah digunakan",
        });
      }
    }

    const wood = await Wood.findByIdAndUpdate(
      req.params.id,
      { code, name, type, unit },
      { new: true, runValidators: true }
    );

    if (!wood) {
      return res.status(404).json({
        success: false,
        message: "Data tidak ditemukan",
      });
    }

    res.status(200).json({
      success: true,
      data: wood,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

// ================= DELETE =================
export const deleteWood = async (req, res) => {
  try {
    const wood = await Wood.findByIdAndDelete(req.params.id);

    if (!wood) {
      return res.status(404).json({
        success: false,
        message: "Data tidak ditemukan",
      });
    }

    res.status(200).json({
      success: true,
      message: "Data berhasil dihapus",
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: error.message,
    });
  }
};

