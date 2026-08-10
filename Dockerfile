# Python 3.13 기준이다. requirements.txt의 audioop-lts가 그 근거 —
# 표준 audioop 모듈이 3.13에서 제거돼서 넣은 대체재이고, sinks.py가
# G.711 μ-law 변환·리샘플링에 그 모듈을 쓴다. 3.12 이하 이미지를 쓰면
# audioop-lts와 표준 모듈이 충돌한다.
FROM python:3.13-slim

# 의존성만 먼저 설치해 레이어를 캐시한다. 코드가 바뀌어도 재설치하지 않는다.
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# brain.py의 ROOT가 Path(__file__).parent.parent이므로 static/questions.json이
# /app/static/에 있어야 한다. server.py·sinks.py·gemini_loader.py는 루트에 있다.
COPY agent/ ./agent/
COPY integrations/ ./integrations/
COPY static/ ./static/
COPY server.py sinks.py gemini_loader.py ./

# 루트로 돌리지 않는다. 컨테이너가 뚫려도 권한을 최소로 묶어둔다.
RUN useradd --create-home --uid 10001 hyope && chown -R hyope:hyope /app
USER hyope

EXPOSE 8000

# 워커를 늘리지 않는 이유가 둘이다.
#  1) 통화 상태가 프로세스 메모리에만 있어서 여러 워커로 나누면 같은 통화의
#     웹소켓과 webhook이 다른 프로세스에 떨어질 수 있다.
#  2) server.py가 기동 시 worker.run_forever를 백그라운드 스레드로 띄운다.
#     워커가 여러 개면 폴링 루프도 여러 개가 돌아 같은 통화 결과를 중복 전송한다.
CMD ["uvicorn", "server:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "1"]
