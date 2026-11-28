/system scheduler
add comment="https://github.com/terrancesiu/routeros" interval=1w name=schedule2000 on-event="/ip/dns/cache/flush;\r\
    \n:delay 5s;\r\
    \n/ip/dns/static/add name=raw.githubusercontent.com forward-to=1.0.0.1 type=FWD\r\
    \n:local URL \"https://raw.githubusercontent.com/terrancesiu/routeros/main/ip/dns/static.rsc\"\r\
    \n:local GET [/tool/fetch mode=https url=\$URL dst-path=static.rsc]\r\
    \n:delay 5s;\r\
    \n:local NAME [/file/get static.rsc name]\r\
    \n:if (\$NAME = \"static.rsc\") do={\r\
    \n/ip/dns/static/remove [find type=FWD (forward-to=1.0.0.1 or forward-to=1.1.1.1 or forward-to=119.29.29.29 or forward-to=223.5.5.5 or forward-to=223.6.6.6)];\r\
    \n/import file-name=\$NAME;\r\
    \n:log/info \"fetch: file \\\"\$NAME\\\" imported\";\r\
    \n/file/remove static.rsc;\r\
    \n:log/info \"fetch: file \\\"\$NAME\\\" removed\";\r\
    \n}" policy=ftp,reboot,read,write,policy,test,password,sniff,sensitive,romon start-date=nov/19/2020 start-time=00:00:00
