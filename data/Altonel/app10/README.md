<div align="center">

# Flask Blog with SQLite - Docker Volume Persistence Demo
A beginner-friendly Docker project demonstrating persistent data storage using Docker volumes with a Python Flask blog application and SQLite database.

<img width="4000" height="2250" alt="Project2_Arch_diagram" src="https://github.com/user-attachments/assets/5f7d48fa-a2e4-4243-8a02-f62745af87cf" />

<a href="https://www.buymeacoffee.com/Dheeraj3" target="_blank">
  <img src="https://cdn.buymeacoffee.com/buttons/v2/default-blue.png" alt="Buy Me A Coffee" height="50">
</a>

## [Subscribe](https://www.youtube.com/@dheeraj-choudhary?sub_confirmation=1) to learn more About Artificial-Intellegence, Machine-Learning, Cloud & DevOps.

<p align="center">
<a href="https://www.linkedin.com/in/dheeraj-choudhary/" target="_blank">
  <img height="100" alt="Dheeraj Choudhary | LinkedIN"  src="https://user-images.githubusercontent.com/60597290/152035581-a7c6c0c3-65c3-4160-89c0-e90ddc1e8d4e.png"/>
</a> 

<a href="https://www.youtube.com/@dheeraj-choudhary?sub_confirmation=1">
    <img height="100" src="https://user-images.githubusercontent.com/60597290/152035929-b7f75d38-e1c2-4325-a97e-7b934b8534e2.png" />
</a>    
</p>
</div>

## 📚 Learning Objectives

By completing this project, you will learn:

- ✅ How to use **Docker Compose** to run Python applications
- ✅ Understanding **Docker volumes** for persistent data storage
- ✅ How SQLite database data survives container restarts and removals
- ✅ Mounting application code and data volumes in containers
- ✅ Port mapping to access containerized applications
- ✅ Working with Python Flask applications in Docker without writing Dockerfiles
- ✅ Best practices for .dockerignore and .gitignore in Docker projects

**Target Audience:** DevOps/Cloud engineers learning Docker fundamentals (no Python development required)

---

## 🔧 Prerequisites

Before starting, ensure you have the following installed:

| Tool | Version | Purpose | Check Installation |
|------|---------|---------|-------------------|
| **Docker** | 20.10+ | Container runtime | `docker --version` |
| **Docker Compose** | 2.0+ | Multi-container orchestration | `docker-compose --version` |

### Installation Links:
- **Docker Desktop** (includes Docker Compose): [https://www.docker.com/products/docker-desktop](https://www.docker.com/products/docker-desktop)
- **Docker Engine** (Linux): [https://docs.docker.com/engine/install/](https://docs.docker.com/engine/install/)

---

## 🚀 Step-by-Step Instructions

### Step 1: Clone the Repository

```bash
git clone https://github.com/yourusername/docker-flask-blog-sqlite-volumes.git
cd docker-flask-blog-sqlite-volumes
```

### Step 2: Review Project Structure

Check that all files are present:

```bash
ls -la
```

You should see:
- `docker-compose.yml` - Docker Compose configuration
- `app.py` - Flask application code
- `requirements.txt` - Python dependencies
- `templates/` - HTML templates directory

### Step 3: Start the Application

Run the application using Docker Compose:

```bash
docker-compose up -d
```

**What happens:**
- `-d` flag runs containers in detached mode (background)
- Docker pulls the `python:3.11-slim` image (first time only)
- Creates a named volume `blog-data` for SQLite database
- Installs Flask dependencies inside the container
- Starts the Flask application on port 5000

**Expected output:**
```
[+] Running 2/2
 ✔ Network docker-flask-blog-sqlite-volumes_default  Created
 ✔ Container flask-blog-app                           Started
```

### Step 4: Verify Container is Running

```bash
docker-compose ps
```

**Expected output:**
```
NAME              IMAGE              STATUS         PORTS
flask-blog-app    python:3.11-slim   Up 10 seconds  0.0.0.0:5000->5000/tcp
```

### Step 5: Access the Application

Open your web browser and navigate to:

```
http://localhost:5000
```

You should see the Flask blog homepage with a welcome post!

### Step 6: Test Data Persistence

#### A. Create a New Blog Post

1. Click **"Create New Post"** button
2. Fill in the form:
   - **Title:** "My First Docker Post"
   - **Author:** "Your Name"
   - **Content:** "Testing Docker volume persistence!"
3. Click **"Publish Post"**

#### B. Stop and Remove the Container

```bash
docker-compose down
```

This removes the container but **keeps the volume data**.

#### C. Restart the Application

```bash
docker-compose up -d
```

#### D. Verify Data Persisted

Visit `http://localhost:5000` again - your blog post should still be there! 🎉

### Step 7: View Container Logs

To see Flask application logs:

```bash
docker-compose logs -f flask-blog
```

Press `Ctrl+C` to exit logs.

### Step 8: Inspect the Volume

Check where Docker stores your SQLite database:

```bash
docker volume ls
```

Get detailed volume information:

```bash
docker volume inspect docker-flask-blog-sqlite-volumes_blog-data
```

### Step 9: Stop the Application

When you're done testing:

```bash
docker-compose down
```

To **remove the volume and all data**:

```bash
docker-compose down -v
```

⚠️ **Warning:** `-v` flag deletes all blog posts permanently!

---

## 📁 Directory Structure

```
docker-flask-blog-sqlite-volumes/
│
├── docker-compose.yml          # Docker Compose config
├── app.py                      # Flask app
├── requirements.txt            # Python dependencies
│
├── templates/                  # HTML templates directory
│   ├── index.html             # Homepage
│   ├── create.html            # Create new post form
│   └── post.html              # Individual post view
│
├── .dockerignore              # Files to exclude
├── .gitignore                 # Files to exclude from Git
├── .env.example               # Environment variables optional
│
└── README.md                  
```

**Note:** The SQLite database file (`blog.db`) is stored in a Docker volume at `/data/blog.db` inside the container, not in your project directory.

---

## 🔍 Troubleshooting

### Issue 1: Port 5000 Already in Use

**Error message:**
```
Error starting userland proxy: listen tcp4 0.0.0.0:5000: bind: address already in use
```

**Solution:**
```bash
# Find what's using port 5000
lsof -i :5000        # macOS/Linux
netstat -ano | findstr :5000   # Windows

# Kill the process or change the port in docker-compose.yml
# Change "5000:5000" to "5001:5000" and access at http://localhost:5001
```

---

### Issue 2: Container Exits Immediately

**Check logs:**
```bash
docker-compose logs flask-blog
```

**Common causes:**
- **Missing requirements.txt**: Ensure file exists
- **Syntax error in app.py**: Check Python code
- **Permission issues**: Run `chmod +x app.py` on Linux/macOS

---

### Issue 3: "Module not found" Error

**Error in logs:**
```
ModuleNotFoundError: No module named 'flask'
```

**Solution:**
```bash
# Rebuild and restart
docker-compose down
docker-compose up -d --build
```

---

### Issue 4: Database File Not Found

**Error:**
```
sqlite3.OperationalError: unable to open database file
```

**Solution:**
- Ensure `/data` directory is created in container
- Check volume mount in docker-compose.yml: `blog-data:/data`
- Restart container: `docker-compose restart`

---

### Issue 5: Changes to app.py Not Reflecting

**Cause:** The application code is mounted as a volume from your local directory.

**Solution:**
```bash
# Restart the container to reload Python code
docker-compose restart
```

**Note:** For auto-reload in development, Flask's debug mode is enabled by default.

---

### Issue 6: Cannot Access Application

**Checklist:**
1. Container is running: `docker-compose ps`
2. Port mapping is correct: Check `ports:` in docker-compose.yml
3. Firewall not blocking: Temporarily disable and test
4. Use `http://localhost:5000` not `https://`

---

### Issue 7: Volume Data Not Persisting

**Check volume exists:**
```bash
docker volume ls | grep blog-data
```

**Inspect volume:**
```bash
docker volume inspect docker-flask-blog-sqlite-volumes_blog-data
```

**If volume is missing:**
- Don't use `docker-compose down -v` (this deletes volumes)
- Use `docker-compose down` to preserve data

---

## ✅ Validation Steps

### 1. Verify Container is Running

```bash
docker-compose ps
```

**Expected:** Status shows "Up" with port 5000 mapped

---

### 2. Check Application Health

**Browser test:**
- Navigate to `http://localhost:5000`
- Should see Flask blog homepage with gradient purple design
- Should see "Welcome to Flask Blog!" post

**Command-line test:**
```bash
curl http://localhost:5000
```

Should return HTML content.

---

### 3. Test Database Functionality

**Create a post:**
1. Click "Create New Post"
2. Fill form and submit
3. Verify post appears on homepage

**View individual post:**
1. Click on post title
2. Should see full post content on dedicated page

---

### 4. Verify Volume Persistence

**Test data survives container removal:**
```bash
# Create a post, then:
docker-compose down
docker-compose up -d

# Visit http://localhost:5000
# Your post should still be there!
```

---

### 5. Check Volume Contents

**List volumes:**
```bash
docker volume ls
```

Should show: `docker-flask-blog-sqlite-volumes_blog-data`

**Inspect volume:**
```bash
docker volume inspect docker-flask-blog-sqlite-volumes_blog-data
```

---

### 6. View Application Logs

```bash
docker-compose logs flask-blog
```

**Should see:**
```
 * Running on all addresses (0.0.0.0)
 * Running on http://127.0.0.1:5000
 * Running on http://172.x.x.x:5000
```

---

### 7. Test CRUD Operations

- ✅ **Create:** Add new blog post
- ✅ **Read:** View all posts on homepage
- ✅ **Read Single:** Click post to view details
- ✅ **Persist:** Data survives `docker-compose down` and `docker-compose up`

---

## 🎓 What You Learned

- ✅ Running Python Flask applications with Docker Compose
- ✅ Using Docker volumes for persistent SQLite database storage
- ✅ Mounting local code into containers for development
- ✅ Port mapping for accessing containerized web applications
- ✅ Managing container lifecycle with docker-compose commands
- ✅ Debugging containerized applications using logs
- ✅ Understanding the difference between container filesystem and volumes

---

## 🧹 Cleanup

**Remove containers (keep data):**
```bash
docker-compose down
```

**Remove containers AND data:**
```bash
docker-compose down -v
```

**Remove Docker image:**
```bash
docker rmi python:3.11-slim
```

---

## 📝 Additional Commands

**Restart application:**
```bash
docker-compose restart
```

**View real-time logs:**
```bash
docker-compose logs -f
```

**Execute commands in container:**
```bash
docker-compose exec flask-blog bash
```

**Check resource usage:**
```bash
docker stats flask-blog-app
```

---

## 🤝 Contributing

This is a learning project. Feel free to:
- Report issues
- Suggest improvements
- Add features for practice

---

## 📄 License

MIT License - Free to use for learning purposes

---

## 🔗 Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Flask Documentation](https://flask.palletsprojects.com/)
- [SQLite Documentation](https://www.sqlite.org/docs.html)

---

**Happy Learning! 🎉**
