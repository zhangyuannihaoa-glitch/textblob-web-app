FROM python:3.11-slim

WORKDIR /app

# 用国内镜像源安装依赖（直连 pypi.org 在国内经常超时）
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
    -i https://pypi.tuna.tsinghua.edu.cn/simple

COPY app.py .

# 语料库直接打进镜像（NLTK 的 brown / wordnet / conll2000 / movie_reviews /
# punkt_tab / averaged_perceptron_tagger_eng，共约 71 MB）。
# 为什么不写成 RUN python -m textblob.download_corpora：
#   构建时需要访问 raw.githubusercontent.com，国内该域名被污染，必然失败。
# 为什么不挂载本地目录：
#   NLTK 3.10 起会拒绝读取"他人可写"的语料目录，而 Windows 挂载进容器的目录
#   权限固定为 0777，会被判定不安全而拒绝加载（报 Resource 'brown' not found）。
# 所以这里 COPY 进来后立刻收紧权限，NLTK 才会正常读取。
COPY nltk_data /root/nltk_data
RUN chmod -R go-w /root/nltk_data

ENV NLTK_DATA=/root/nltk_data

# 百度密钥通过环境变量传入，不写进镜像：
#   -e BAIDU_APPID=xxx -e BAIDU_SECRET=xxx

EXPOSE 8501

CMD ["streamlit", "run", "app.py", "--server.port=8501", "--server.address=0.0.0.0", "--server.headless=true"]
