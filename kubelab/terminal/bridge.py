import os,pty,struct,fcntl,termios,json,select,signal,sys
pid,fd=pty.fork()
if not pid:
    os.execl('/bin/bash','bash','--rcfile','/etc/cka-bashrc','-i')
pending=b''
try:
    while True:
        ready,_,_=select.select([0,fd],[],[])
        if 0 in ready:
            chunk=os.read(0,65536)
            if not chunk:break
            pending+=chunk
            while b'\n' in pending:
                line,pending=pending.split(b'\n',1)
                msg=json.loads(line)
                if 'cols' in msg:
                    fcntl.ioctl(fd,termios.TIOCSWINSZ,struct.pack('HHHH',msg['rows'],msg['cols'],0,0))
                elif 'data' in msg:
                    data=msg['data'].encode()
                    while data:data=data[os.write(fd,data):]
        if fd in ready:
            out=os.read(fd,65536)
            if not out:break
            os.write(1,out)
except OSError:
    pass
finally:
    os.close(fd)
    try:os.killpg(pid,signal.SIGHUP)
    except ProcessLookupError:pass
