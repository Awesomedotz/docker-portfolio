FROM nginx:alpine
COPY mypage.html /usr/share/nginx/html/index.html
COPY mypage.html /usr/share/nginx/html/mypage.html
COPY Work.html /usr/share/nginx/html/Work.html
COPY Work.html /usr/share/nginx/html/work.html
COPY images /usr/share/nginx/html/images