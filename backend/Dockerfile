# syntax=docker/dockerfile:1
FROM node:20-slim

WORKDIR /app/backend

ENV NODE_ENV=production
ENV PORT=5000

# Cài dependencies production (bao gồm mssql để kết nối SQL Server qua TCP)
COPY backend/package.json ./
RUN npm install --omit=dev && npm cache clean --force

# Copy mã nguồn backend và script khởi tạo CSDL
COPY backend/ ./
COPY database/init_database.sql /app/database/init_database.sql

# Tạo thư mục uploads cho Multer
RUN mkdir -p /app/backend/uploads

EXPOSE 5000

HEALTHCHECK --interval=15s --timeout=5s --start-period=35s --retries=5 \
  CMD node -e "fetch('http://127.0.0.1:5000/api/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"

CMD ["node", "server.js"]
