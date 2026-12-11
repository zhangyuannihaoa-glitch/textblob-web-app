import hashlib
import os
import random

import requests
import streamlit as st
from textblob import TextBlob, Word

st.set_page_config(page_title="TextBlob 全功能演示", layout="wide")


# ---------- 凭据读取：会话内填写 > secrets.toml > 环境变量 ----------
def _cred(name):
    if st.session_state.get(f"_cred_{name}"):
        return st.session_state[f"_cred_{name}"]
    try:
        if name in st.secrets and st.secrets[name]:
            return str(st.secrets[name])
    except Exception:
        pass
    return os.environ.get(name, "")


def baidu_translate(q, to="zh"):
    """调用百度通用文本翻译。"""
    appid = _cred("BAIDU_APPID")
    secret = _cred("BAIDU_SECRET")
    if not appid or not secret:
        raise RuntimeError("尚未配置 APP ID / 密钥")
    salt = str(random.randint(10000, 99999))
    sign = hashlib.md5((appid + q + salt + secret).encode("utf-8")).hexdigest()
    resp = requests.get(
        "https://fanyi-api.baidu.com/api/trans/vip/translate",
        params={"q": q, "from": "auto", "to": to,
                "appid": appid, "salt": salt, "sign": sign},
        timeout=10,
    )
    data = resp.json()
    if "trans_result" not in data:
        code = data.get("error_code", "?")
        msg = data.get("error_msg", data)
        raise RuntimeError(f"百度接口返回错误 {code}：{msg}")
    return data["trans_result"][0]["dst"]


# ---------- 侧边栏：百度翻译配置 ----------
with st.sidebar:
    st.subheader("百度翻译配置")
    configured = bool(_cred("BAIDU_APPID") and _cred("BAIDU_SECRET"))
    st.caption("状态：" + ("已配置 ✓" if configured else "未配置（⑧ 翻译功能不可用）"))

    with st.expander("填写 / 修改密钥", expanded=not configured):
        appid_in = st.text_input(
            "APP ID",
            value=_cred("BAIDU_APPID"),
            key="in_appid",
            placeholder="百度翻译开放平台 → 管理控制台 → 应用信息",
        )
        secret_in = st.text_input(
            "密钥",
            value=_cred("BAIDU_SECRET"),
            key="in_secret",
            type="password",
            placeholder="与应用一一对应的那串密钥",
        )
        if st.button("保存到本次会话"):
            st.session_state["_cred_BAIDU_APPID"] = appid_in.strip()
            st.session_state["_cred_BAIDU_SECRET"] = secret_in.strip()
            st.success("已保存，本次会话内有效（重启后需重新填，或写进 secrets.toml）")
            st.rerun()

    if st.button("测试连接（译 hello 为中文）"):
        try:
            st.success("连接成功：" + baidu_translate("hello"))
        except Exception as e:
            st.error(f"失败：{e}")

    st.divider()
    st.caption(
        "申请地址：fanyi-api.baidu.com → 注册登录 → 开通「通用文本翻译」→ 创建应用。\n\n"
        "个人开发者有免费额度，学生项目足够用。"
    )

# ---------- 主区 ----------
st.title("TextBlob 全功能演示")
st.caption("输入一段英文文本，展示 TextBlob 的全部能力（不止情感分析）")

text = st.text_area(
    "输入英文文本",
    "TextBlob is a great library for natural language processing. "
    "I love it! It can tag words and extract noun phrases.",
    height=140,
)

if not text.strip():
    st.stop()

blob = TextBlob(text)

# ① 情感分析
st.header("① 情感分析 Sentiment")
col1, col2 = st.columns(2)
col1.metric("极性 polarity", round(blob.sentiment.polarity, 4), help="-1 负面 ~ +1 正面")
col2.metric("主观性 subjectivity", round(blob.sentiment.subjectivity, 4), help="0 客观 ~ 1 主观")
st.write("逐句情感：", [(str(s), round(s.sentiment.polarity, 3)) for s in blob.sentences])

# ② 分词
st.header("② 分词 Tokenization")
st.write("单词 words：", blob.words)
st.write("句子 sentences：", [str(s) for s in blob.sentences])

# ③ 词性标注
st.header("③ 词性标注 POS Tags")
st.write(blob.tags)

# ④ 名词短语提取
st.header("④ 名词短语 Noun Phrases")
st.write(blob.noun_phrases)

# ⑤ 词频统计
st.header("⑤ 词频统计 Word Frequencies")
st.write(dict(blob.word_counts))

# ⑥ n-grams
st.header("⑥ n-grams")
n = st.slider("选择 n", 1, 5, 2, key="ngram")
st.write(blob.ngrams(n))

# ⑦ 拼写纠正
st.header("⑦ 拼写纠正 Spelling Correction")
try:
    st.write(blob.correct())
except Exception as e:
    st.warning(f"拼写纠正不可用：{e}")

# ⑧ 翻译（TextBlob 0.20 已移除内置 translate/detect_language，改用百度翻译）
st.header("⑧ 语言检测 / 翻译")
st.caption("TextBlob 0.20 已移除 detect_language() / translate()（原实现依赖 Google 接口）。此处改用百度翻译。")

target = {"中文 zh": "zh", "英文 en": "en", "日文 jp": "jp", "韩文 kor": "kor"}
colA, colB = st.columns([1, 1])
with colA:
    tgt_label = st.selectbox("目标语言", list(target.keys()), index=0)
with colB:
    st.write("")
    st.write("")
    do_translate = st.button("翻译当前文本")

if do_translate:
    try:
        st.success(baidu_translate(text, to=target[tgt_label]))
    except Exception as e:
        st.error(f"翻译失败：{e}")

# ⑨ 词形变化 / 词形还原
st.header("⑨ 词形变化 / 词形还原")
word = st.text_input("输入一个单词（演示单复数/还原）", "leaf")
if word.strip():
    w = Word(word.strip())
    cols = st.columns(3)
    for col, (label, fn) in zip(
        cols,
        [("单数化 singularize", "singularize"),
         ("复数化 pluralize", "pluralize"),
         ("词形还原 lemmatize", "lemmatize")],
    ):
        try:
            col.write(f"{label}：{getattr(w, fn)()}")
        except Exception as e:
            col.warning(f"{label} 不可用：{e}")
    st.caption("提示：Word('leaves').pluralize() 会得到 'leavess'，因为复数形式会先被还原成单数再加 s；"
               "想干净地演示，用单数词如 leaf。")

# ⑩ WordNet
st.header("⑩ WordNet（释义 / 同义词集）")
if word.strip():
    w2 = Word(word.strip())
    try:
        st.write("释义 definitions：", w2.definitions)
    except Exception as e:
        st.warning(f"WordNet 释义不可用：{e}")
    try:
        st.write("同义词集 synsets：", w2.synsets)
    except Exception as e:
        st.warning(f"WordNet 同义词集不可用：{e}")

# ⑪ 句法解析
st.header("⑪ 句法解析 Parsing")
try:
    st.write(blob.parse())
except Exception as e:
    st.warning(f"句法解析不可用：{e}")

# ⑫ 文本分类（进阶）
st.header("⑫ 文本分类 Classification（进阶）")
if st.button("训练一个小分类器并分类当前文本"):
    try:
        from textblob.classifiers import NaiveBayesClassifier

        train = [
            ("I love this movie", "pos"),
            ("This is great", "pos"),
            ("I hate this", "neg"),
            ("This is terrible", "neg"),
        ]
        cl = NaiveBayesClassifier(train)
        st.write("训练集：", train)
        st.write("分类结果：", cl.classify(text))
    except Exception as e:
        st.error(f"分类器不可用：{e}")

st.divider()
st.caption("①–⑦、⑨–⑫ 均可离线运行；⑧ 翻译需在左侧配置百度 APP ID 与密钥。")
