import jwt from "jsonwebtoken";

export const authenticate = (req, res, next) => {
    let token = req.headers.authorization?.split(" ")[1];

    if (!token) {
        token = req.cookies.jwt;
    }

    if (!token) {
        return res.status(401).json({ message: "Tidak ada token" });
    }

    try {
        const decoded = jwt.verify(token, process.env.SESION);
        req.user = decoded;
        next();
    } catch (err) {
        return res.status(401).json({ message: "Token tidak valid atau expired" });
    }
};

export const isAdmin = (req, res, next) => {
    if (!req.user || req.user.role !== "admin") {
        return res.status(403).json({ message: "Akses ditolak (Admin only)" });
    }
    next();
};