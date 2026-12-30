import json,yaml,copy,shlex
from pathlib import Path
bank=[]
ns='cka-drills'
def add(title,q,a,h,seed=None,cli=''):
    bank.append(dict(id=len(bank)+1,topic=group,title=title,q=q,answer=a,hint=h,seed=seed,cli=cli))
def obj(kind,name,v='v1',**fields):return dict(apiVersion=v,kind=kind,metadata=dict(name=name),**fields)
def podspec(**opts):
    c=dict(name='app',image='nginx:alpine')
    c.update(opts)
    return dict(containers=[c])
def pod(**opts):return obj('Pod','web',spec=podspec(**opts))
def deploy(n=1,**opts):
    labels=dict(app='web')
    return obj('Deployment','web','apps/v1',spec=dict(replicas=n,selector=dict(matchLabels=labels),template=dict(metadata=dict(labels=labels),spec=podspec(**opts))))
def web(t,q,fields,h,seed=None):
    a=deploy();a['spec']['template']['spec'].update(fields)
    add(t,'Deployment web · 1 replica. '+q,a,h,seed)
def app(t,q,fields,h,seed=None,cli=""):
    a=deploy(**fields)
    add(t,'Deployment web · 1 replica. '+q,a,h,seed,cli)
group='Pod và vòng đời'
add('Web đầu tiên','Tạo Pod web, container app dùng nginx:alpine, khai báo cổng 80.',pod(ports=[dict(containerPort=80)]),'Cổng được khai báo ở cấp container.')
a=pod();a['metadata']['labels']={'env':'prod','tier':'api'}
add('Phân loại Pod','Gắn hai nhãn env=prod và tier=api cho Pod web có sẵn.',a,'Nhãn nằm ở metadata. Có thể sửa tại chỗ.',pod(),'kubectl label pod web env=prod tier=api')
a=pod();a['metadata']['annotations']={'owner':'platform'}
add('Chủ sở hữu','Bổ sung annotation owner=platform cho Pod web.',a,'Annotation lưu thông tin mô tả, không tham gia selector.',pod(),'kubectl annotate pod web owner=platform')
for t,q,extra,h in [
('Không chạy lại','Giữ Pod sau khi tiến trình kết thúc, không khởi động lại.',dict(restartPolicy='Never'),'Đặt restartPolicy tại spec.'),
('Giới hạn thời gian','Đặt thời gian hoạt động tối đa 300 giây.',dict(activeDeadlineSeconds=300),'Giới hạn này áp dụng cho cả Pod.'),
('Dừng có kiểm soát','Cho ứng dụng 15 giây kết thúc khi xóa Pod.',dict(terminationGracePeriodSeconds=15),'Kubelet chờ khoảng thời gian ân hạn trước khi buộc dừng.'),
('Hostname nội bộ','Đặt hostname của Pod thành portal.',dict(hostname='portal'),'Hostname có thể khác tên tài nguyên.'),
('Bản ghi cục bộ','Ánh xạ api.lab sang 10.10.0.9 qua hostAliases.',dict(hostAliases=[dict(ip='10.10.0.9',hostnames=['api.lab'])]),'Đặt hostAliases ở cấp Pod thay vì sửa trực tiếp /etc/hosts.'),
('Chờ khởi tạo','Thêm init container init dùng busybox:1.37 chạy sh -c "echo ready".',dict(initContainers=[dict(name='init',image='busybox:1.37',command=['sh','-c','echo ready'])]),'Init container phải hoàn thành trước khi app chạy.'),
('Native sidecar','Thêm sidecar tên audit dùng busybox:1.37, command sleep 3600. Dùng init container khởi động lại liên tục.',dict(initContainers=[dict(name='audit',image='busybox:1.37',command=['sleep','3600'],restartPolicy='Always')]),'Đặt restartPolicy trên phần tử initContainers.')]:
    a=pod();a['spec'].update(extra);add(t,'Tạo Pod web với app dùng nginx:alpine. '+q,a,h)
group='Triển khai và điều phối'
add('Tăng công suất','Tăng Deployment web từ 1 lên 3 bản.',deploy(3),'Thay số replica mong muốn.',deploy(),'kubectl scale deploy web --replicas=3')
add('Tạm ngừng workload','Đưa web về 0 replica, giữ Deployment để bật lại.',deploy(0),'Không xóa Deployment.',deploy(),'kubectl scale deploy web --replicas=0')
for t,q,fields,h in [
('Không chạy song song','Dùng chiến lược Recreate.',dict(strategy=dict(type='Recreate')),'Chiến lược ở spec của Deployment.'),
('Rollout không gián đoạn','RollingUpdate với maxSurge 1 và maxUnavailable 0, nhập dạng số.',dict(strategy=dict(type='RollingUpdate',rollingUpdate=dict(maxSurge=1,maxUnavailable=0))),'Cho phép dư một Pod trong quá trình thay thế.'),
('Độ ổn định','Đặt thời gian Ready tối thiểu 20 giây trước khi coi Pod là Available.',dict(minReadySeconds=20),'Phân biệt Ready và Available.'),
('Lưu phiên bản','Chỉ giữ 3 ReplicaSet cũ.',dict(revisionHistoryLimit=3),'Tìm revisionHistoryLimit.'),
('Phát hiện kẹt','Đặt giới hạn không tiến triển của rollout là 90 giây.',dict(progressDeadlineSeconds=90),'Quá hạn sẽ phát sinh điều kiện trạng thái.'),
('Đóng băng cập nhật','Tạm dừng rollout cho web đang có.',dict(paused=True),'Có thể dùng nhóm lệnh rollout.')]:
    a=deploy();a['spec'].update(fields);add(t,'Deployment web · 1 replica. '+q,a,h,deploy() if 'paused' in fields else None)
a=deploy();a['kind']='DaemonSet';del a['spec']['replicas']
add('Tác nhân trên từng máy','Tạo DaemonSet web, selector và nhãn app=web, container app chạy nginx:alpine.',a,'DaemonSet tự quyết định số Pod dựa vào số node phù hợp.')
a=deploy(2);a['kind']='StatefulSet';a['spec']['serviceName']='web-headless'
add('Danh tính ổn định','Tạo StatefulSet web với 2 replica và serviceName web-headless. Chỉ chấm khai báo StatefulSet.',a,'Tên Pod được gắn chỉ số ổn định.')
group='Lập lịch và tài nguyên'
web('Chọn hệ điều hành','Chỉ chạy trên Linux bằng nodeSelector.',{'nodeSelector':{'kubernetes.io/os':'linux'}},'Kiểm tra nhãn hệ điều hành của node.')
web('Sửa Pending','Thay nodeSelector disk=missing bằng kubernetes.io/os=linux. Bỏ điều kiện cũ.',{'nodeSelector':{'kubernetes.io/os':'linux'}},'Xem Events rồi sửa spec.template.spec.nodeSelector.',(lambda d:(d['spec']['template']['spec'].update(nodeSelector={'disk':'missing'}) or d))(deploy()))
web('Dung nạp taint','Toleration dedicated=build, hiệu ứng NoSchedule, toán tử Equal.',dict(tolerations=[dict(key='dedicated',operator='Equal',value='build',effect='NoSchedule')]),'Không cần gắn taint lên node thật.')
web('Chấp nhận mọi giá trị','Dung nạp mọi giá trị khóa spot với NoExecute trong 60 giây.',dict(tolerations=[dict(key='spot',operator='Exists',effect='NoExecute',tolerationSeconds=60)]),'Exists không cần value.')
term=dict(matchExpressions=[dict(key='kubernetes.io/os',operator='In',values=['linux'])])
for hard in [True,False]:
    aff=dict(requiredDuringSchedulingIgnoredDuringExecution=dict(nodeSelectorTerms=[term])) if hard else dict(preferredDuringSchedulingIgnoredDuringExecution=[dict(weight=80,preference=term)])
    web('Node affinity cứng' if hard else 'Ưu tiên Linux','Dùng nodeAffinity với kubernetes.io/os In [linux], '+('bắt buộc.' if hard else 'ưu tiên trọng số 80.'),dict(affinity=dict(nodeAffinity=aff)),'Chú ý cấu trúc nodeSelectorTerms và preference khác nhau.')
web('Phân bố theo hostname','Dùng topologySpreadConstraints cho app=web, hostname, maxSkew 1, ScheduleAnyway.',dict(topologySpreadConstraints=[dict(labelSelector=dict(matchLabels=dict(app='web')),topologyKey='kubernetes.io/hostname',maxSkew=1,whenUnsatisfiable='ScheduleAnyway')]),'Quy tắc mềm vẫn cho phép lập lịch khi chỉ có một node.')
for t,q,r in [('Đặt chỗ','Yêu cầu CPU 100m và RAM 64Mi.',dict(requests=dict(cpu='100m',memory='64Mi'))),('Guaranteed','Đặt requests và limits cùng bằng CPU 100m, RAM 64Mi.',dict(requests=dict(cpu='100m',memory='64Mi'),limits=dict(cpu='100m',memory='64Mi'))),('Burstable','Yêu cầu CPU 50m và RAM 32Mi, giới hạn 200m và 128Mi.',dict(requests=dict(cpu='50m',memory='32Mi'),limits=dict(cpu='200m',memory='128Mi')))]:
    app(t,q,dict(resources=r),'Đơn vị m là một phần nghìn CPU. Mi là mebibyte.')

group='Service và Ingress'
def svc(port=80,target=80,label='web',**kw):return obj('Service','portal',spec=dict(selector=dict(app=label),ports=[dict(port=port,targetPort=target)],**kw))
for title,q,answer,bad in [
('Cổng nội bộ','Tạo ClusterIP 8080 tới 80.',svc(8080,type='ClusterIP'),None),
('Không có backend','Sửa selector để khớp app=web. Giữ cổng 80.',svc(),svc(label='gone')),
('Sai cổng đích','Giữ port 80, đổi đích từ 8088 về 80.',svc(),svc(target=8088)),
('Phiên cố định','Cổng 80, bật sessionAffinity theo IP client.',svc(sessionAffinity='ClientIP'),None),
('Service không IP ảo','Tạo headless Service cổng 80.',svc(clusterIP='None'),None),
('Cổng đặt tên','Cổng 80 chuyển đến cổng tên http của Pod.',svc(target='http'),None),
('Mở NodePort','Dùng NodePort được cấp tự động, hai cổng 80.',svc(type='NodePort'),None)]:
    add(title,'Service portal chọn app=web. '+q,answer,'Đối chiếu spec.selector và spec.ports. Bài này chỉ chấm Service.',bad)
add('Bí danh DNS','Tạo Service portal kiểu ExternalName trỏ tới api.example.org.',obj('Service','portal',spec=dict(type='ExternalName',externalName='api.example.org')),'Đích là tên DNS, không đặt selector.')
def ing(mode='Prefix',port=80):
    path=dict(path='/shop',pathType=mode,backend=dict(service=dict(name='portal',port=dict(number=port))))
    return obj('Ingress','edge','networking.k8s.io/v1',spec=dict(rules=[dict(host='store.test',http=dict(paths=[path]))]))
for mode in ['Exact','Prefix']:
    add('Route '+mode,'Ingress edge, host store.test, đường dẫn /shop kiểu '+mode+' tới portal cổng 80. Chấm cấu hình.',ing(mode),'Backend trỏ đến cổng Service.',ing(mode,8088) if mode=='Prefix' else None)
group='Cấu hình và sức khỏe'
def cm(**kw):return obj('ConfigMap','settings',data=kw)
add('Cấu hình ứng dụng','ConfigMap settings cần hai khóa MODE=prod và LOG=info.',cm(MODE='prod',LOG='info'),'Có thể dùng nhiều cờ from-literal.',None,'kubectl create configmap settings --from-literal=MODE=prod --from-literal=LOG=info')
add('Sửa chế độ','Đổi MODE từ debug sang prod trong settings, giữ REGION=asia.',cm(MODE='prod',REGION='asia'),'Sửa một khóa dữ liệu.',cm(MODE='debug',REGION='asia'))
a=cm(VERSION='v1');a['immutable']=True
add('Khóa cấu hình','Tạo ConfigMap settings bất biến với VERSION=v1.',a,'immutable nằm ngang hàng với data.')
app('Biến môi trường','Đặt COLOR=green trong container app.',dict(env=[dict(name='COLOR',value='green')]),'Sửa Pod template để thay thế Pod.',deploy(env=[dict(name='COLOR',value='red')]))
app('Downward API','Biến MY_NAME lấy metadata.name của Pod.',dict(env=[dict(name='MY_NAME',valueFrom=dict(fieldRef=dict(fieldPath='metadata.name')))]),'Tìm fieldRef trong env.valueFrom.')
app('Nạp ConfigMap','Nạp tất cả khóa từ settings đã có bằng envFrom.',dict(envFrom=[dict(configMapRef=dict(name='settings'))]),'Tham chiếu theo tên trong cùng namespace.',cm(MODE='prod'))
for key,title,details,probe in [
('readinessProbe','Chưa sẵn sàng','HTTP GET / cổng 80 mỗi 5 giây',dict(httpGet=dict(path='/',port=80),periodSeconds=5)),
('livenessProbe','Kiểm tra tiến trình','TCP cổng 80, chờ ban đầu 10 giây',dict(tcpSocket=dict(port=80),initialDelaySeconds=10)),
('startupProbe','Khởi động chậm','HTTP GET / cổng 80, 30 lần thất bại cách nhau 2 giây',dict(httpGet=dict(path='/',port=80),failureThreshold=30,periodSeconds=2))]:
    app(title,'Cấu hình '+key+' bằng '+details+'.',{key:probe},'Probe nằm trên container app.',deploy(readinessProbe=dict(httpGet=dict(port=8888,path='/'))) if key=='readinessProbe' else None)
app('Sửa ảnh ứng dụng','Khắc phục ImagePullBackOff bằng image nginx:alpine.',{},'Đọc Events và sửa image cho container app.',deploy(image='nginx:lab-missing'),'kubectl set image deployment/web app=nginx:alpine')
group='RBAC và bảo vệ Pod'
add('Danh tính riêng','Tạo ServiceAccount robot.',obj('ServiceAccount','robot'),'Danh tính này nằm trong namespace.',None,'kubectl create serviceaccount robot')
a=obj('ServiceAccount','robot');a['automountServiceAccountToken']=False
add('Tắt gắn token','Sửa robot để không tự gắn token.',a,'Đặt automountServiceAccountToken ở cấp tài nguyên.',obj('ServiceAccount','robot'))
def role(resources,verbs,api=''):
    return obj('Role','reader','rbac.authorization.k8s.io/v1',rules=[dict(apiGroups=[api],resources=resources.split(),verbs=verbs.split())])
for title,res,verbs,api in [('Theo dõi Pod','pods','get list watch',''),('Chỉ đọc nhật ký','pods/log','get',''),('Kiểm kê ứng dụng','deployments replicasets','get list','apps'),('Quản lý ConfigMap','configmaps','get patch update','')]:
    add(title,'Tạo Role reader chỉ có một rule cho '+res+' với quyền '+verbs+'.',role(res,verbs,api),'Chọn đúng API group và không cấp dư quyền.')
add('Gắn quyền','Tạo RoleBinding access gắn Role reader cho ServiceAccount robot trong cka-drills.',obj('RoleBinding','access','rbac.authorization.k8s.io/v1',subjects=[dict(kind='ServiceAccount',name='robot',namespace=ns)],roleRef=dict(kind='Role',name='reader',apiGroup='rbac.authorization.k8s.io')),'Chỉ chấm khai báo binding. Role và tài khoản được tạo sẵn.',[obj('ServiceAccount','robot'),role('pods','get')])
web('Không cần API','Tắt tự động gắn token cho Pod.',dict(automountServiceAccountToken=False),'Đặt trong spec của mẫu Pod.')
app('Bỏ đặc quyền','Đặt allowPrivilegeEscalation=false và drop ALL capabilities.',dict(securityContext=dict(allowPrivilegeEscalation=False,capabilities=dict(drop=['ALL']))),'Áp dụng lên container, không phải toàn Deployment.')
web('Seccomp mặc định','Dùng seccompProfile RuntimeDefault cho cả Pod.',dict(securityContext=dict(seccompProfile=dict(type='RuntimeDefault'))),'Kiểm tra Pod securityContext.')
group='NetworkPolicy'
def sel(**labels):return dict(matchLabels=labels)
def policy(src=None,out=False,port=None,proto='TCP'):
    s=dict(podSelector=sel(app='api'),policyTypes=['Egress' if out else 'Ingress'])
    if src is not None:
        rule={('to' if out else 'from'):src}
        if port:rule['ports']=[dict(protocol=proto,port=port)]
        s['egress' if out else 'ingress']=[rule]
    return obj('NetworkPolicy','guard','networking.k8s.io/v1',spec=s)
front=dict(podSelector=sel(app='front'));team=dict(namespaceSelector=sel(team='blue'))
for title,q,args in [
('Chặn chiều vào','Cô lập Ingress, không thêm rule cho phép.',[]),
('Chặn chiều ra','Cô lập Egress, không thêm rule cho phép.',[None,True]),
('Giao tiếp nội bộ','Ingress từ Pod app=front cùng namespace.',[[front]]),
('Chỉ cổng HTTPS','Ingress từ app=front cùng namespace qua TCP 443.',[[front],False,443]),
('Tin cậy namespace','Ingress từ mọi Pod trong namespace có nhãn team=blue.',[[team]]),
('Điều kiện AND','Ingress từ Pod app=front đồng thời nằm trong namespace team=blue.',[[{**front,**team}]]),
('Điều kiện OR','Ingress từ app=front cùng namespace hoặc mọi Pod ở namespace team=blue.',[[front,team]]),
('Dải mạng văn phòng','Ingress TCP 8080 từ CIDR 192.168.0.0/16, trừ 192.168.1.0/24.',[[dict(ipBlock={'cidr':'192.168.0.0/16','except':['192.168.1.0/24']})],False,8080]),
('Truy vấn DNS','Egress UDP 53 tới namespace kubernetes.io/metadata.name=kube-system.',[[dict(namespaceSelector=dict(matchLabels={'kubernetes.io/metadata.name':'kube-system'}))],True,53,'UDP']),
('Kết nối cơ sở dữ liệu','Egress TCP 5432 tới Pod app=db cùng namespace.',[[dict(podSelector=sel(app='db'))],True,5432])]:
    add(title,'NetworkPolicy guard chọn app=api. Khai báo đúng một chiều theo yêu cầu. '+q,policy(*args),'Hai selector trong một phần tử là AND. Hai phần tử riêng là OR. Chấm cấu hình policy.',policy([front,team]) if title=='Điều kiện AND' else None)

group='Volume và lưu trữ'
def claim(size='128Mi',**extra):return obj('PersistentVolumeClaim','cache',spec=dict(storageClassName='local-path',accessModes=['ReadWriteOnce'],resources=dict(requests=dict(storage=size)),**extra))
add('Yêu cầu ổ đĩa','Tạo PVC cache, local-path, ReadWriteOnce, 128Mi.',claim(),'Pending có thể bình thường khi chờ Pod sử dụng.')
add('Chọn PV tĩnh','Khai báo PVC cache 256Mi, local-path, ReadWriteOnce, chỉ định volumeName lab-pv. Không cần tạo PV.',claim('256Mi',volumeName='lab-pv'),'Chỉ chấm ý định liên kết.')
add('Lọc ổ bằng nhãn','Khai báo PVC cache 128Mi với local-path, ReadWriteOnce và selector disk=fast. Chỉ chấm cấu hình.',claim(selector=sel(disk='fast')),'Selector yêu cầu PV có sẵn thỏa mãn.')
for title,desc,volume,path,attrs,seed in [
('Ổ tạm','emptyDir trên đĩa',dict(emptyDir={}),'/scratch',{},None),
('Ổ RAM','emptyDir Memory giới hạn 32Mi',dict(emptyDir=dict(medium='Memory',sizeLimit='32Mi')),'/ram',{},None),
('Dữ liệu bền','PVC cache đã có',dict(persistentVolumeClaim=dict(claimName='cache')),'/data',{},claim()),
('Chỉ đọc','PVC cache có sẵn, đặt readOnly ở volumeMount',dict(persistentVolumeClaim=dict(claimName='cache')),'/view',dict(readOnly=True),claim()),
('Gắn ConfigMap','ConfigMap settings có sẵn',dict(configMap=dict(name='settings')),'/config',{},cm(MODE='prod')),
('Gắn một khóa','ConfigMap settings với subPath MODE',dict(configMap=dict(name='settings')),'/tmp/mode',dict(subPath='MODE'),cm(MODE='prod')),
('Thông tin Pod ra tệp','downwardAPI ghi metadata.name ra name.txt',dict(downwardAPI=dict(items=[dict(path='name.txt',fieldRef=dict(fieldPath='metadata.name'))])),'/info',{},None)]:
    a=pod(volumeMounts=[dict(name='data',mountPath=path,**attrs)]);a['spec']['volumes']=[dict(name='data',**volume)]
    add(title,'Pod web, container app dùng nginx:alpine. Volume data dùng '+desc+', mount tại '+path+'.',a,'Tên volumeMount phải khớp tên volume.',seed)
group='Batch và tự động hóa'
def job(**opts):
    s=podspec();s['containers']=[dict(name='task',image='busybox:1.37',command=['echo','done'])];s['restartPolicy']='Never'
    return obj('Job','batch','batch/v1',spec=dict(template=dict(spec=s),**opts))
for t,q,f in [('Chạy một lần','Hoàn thành một lần.',dict(completions=1)),('Chạy song song','4 lần hoàn thành, tối đa 2 song song.',dict(completions=4,parallelism=2)),('Không thử lại','Không thử lại khi lỗi.',dict(backoffLimit=0)),('Deadline','Giới hạn toàn Job trong 120 giây.',dict(activeDeadlineSeconds=120)),('Tạm dừng Job','Tạo Job ở trạng thái suspend.',dict(suspend=True)),('Indexed Job','3 lần hoàn tất, đánh chỉ số từng lần.',dict(completions=3,completionMode='Indexed'))]:
    add(t,'Tạo Job batch. '+q,job(**f),'Đặt thuộc tính của Job ở spec, restartPolicy ở mẫu Pod.')
for t,q,f in [('Định kỳ','Mỗi 15 phút.',dict(schedule='*/15 * * * *')),('Không chồng lịch','Mỗi giờ vào phút 0, cấm chạy chồng.',dict(schedule='0 * * * *',concurrencyPolicy='Forbid')),('Dừng lịch','Nửa đêm mỗi ngày, tạm dừng lịch.',dict(schedule='0 0 * * *',suspend=True)),('Giữ lịch sử','Mỗi ngày 02:30 UTC, lưu 2 lần thành công và 1 lần lỗi.',dict(schedule='30 2 * * *',timeZone='Etc/UTC',successfulJobsHistoryLimit=2,failedJobsHistoryLimit=1))]:
    add(t,'CronJob batch. '+q,obj('CronJob','batch','batch/v1',spec=dict(jobTemplate={'spec':job()['spec']},**f)),'Lịch nằm ở spec.schedule. Job nằm trong spec.jobTemplate.')
group='Độ sẵn sàng và giới hạn'
for t,q,f in [('Duy trì tối thiểu','Giữ ít nhất 2 Pod.',dict(minAvailable=2)),('Giới hạn gián đoạn','Cho phép gián đoạn tối đa 25%.',dict(maxUnavailable='25%')),('Trục xuất Pod lỗi','Giữ ít nhất 1 Pod và cho phép đẩy Pod không khỏe với AlwaysAllow.',dict(minAvailable=1,unhealthyPodEvictionPolicy='AlwaysAllow'))]:
    add(t,'Tạo PodDisruptionBudget budget chọn app=web. '+q,obj('PodDisruptionBudget','budget','policy/v1',spec=dict(selector=sel(app='web'),**f)),'Chỉ đặt một trong hai ngưỡng minAvailable hoặc maxUnavailable.')
for t,q,f in [('Hạn mức Pod','Tối đa 8 Pod.',{'pods':'8'}),('Hạn mức tài nguyên','Tổng CPU yêu cầu 2 và RAM yêu cầu 1Gi.',{'requests.cpu':'2','requests.memory':'1Gi'}),('Hạn mức lưu trữ','Tối đa 4 PVC và tổng yêu cầu ổ 2Gi.',{'persistentvolumeclaims':'4','requests.storage':'2Gi'})]:
    add(t,'ResourceQuota budget. '+q,obj('ResourceQuota','budget',spec=dict(hard=f)),'Các khóa hạn mức nằm trong spec.hard.')
for title,resource,metric,value in [('HPA CPU','cpu','Utilization',65),('HPA RAM','memory','AverageValue','96Mi')]:
    target=dict(type=metric);target['averageUtilization' if metric=='Utilization' else 'averageValue']=value
    add(title,'HPA autoscaling/v2 tên scale-web cho Deployment web. Từ 1 đến 4 replica, '+resource+' '+metric+' '+str(value)+'. Chỉ chấm spec, cụm này không bật metrics-server.',obj('HorizontalPodAutoscaler','scale-web','autoscaling/v2',spec=dict(scaleTargetRef=dict(apiVersion='apps/v1',kind='Deployment',name='web'),minReplicas=1,maxReplicas=4,metrics=[dict(type='Resource',resource=dict(name=resource,target=target))])),'Kiểm tra loại metric và đơn vị.',deploy(resources=dict(requests=dict(cpu='100m'))))
add('Hạn mức Service','ResourceQuota budget giới hạn 5 Service, tối đa 1 NodePort.',obj('ResourceQuota','budget',spec=dict(hard={'services':'5','services.nodeports':'1'})),'Đặt cả hai khóa trong spec.hard.')
add('Dọn Job tự động','Tạo Job batch, đặt TTL 600 giây sau khi xong.',job(ttlSecondsAfterFinished=600),'Đặt ttlSecondsAfterFinished tại spec của Job.')
assert len(bank)==100
header="""#!/usr/bin/env bash
set -euo pipefail
[[ $(kubectl config current-context) == cka-drills ]] || { echo 'Cần context cka-drills'; exit 1; }
k(){ kubectl -n cka-drills "$@"; }
"""
check="""def fits($w):
 . as $got |
 if ($w|type)=="object" then (type=="object" and all($w|keys[]; . as $key | ($got|has($key)) and ($got[$key]|fits($w[$key]))))
 elif ($w|type)=="array" then (type=="array" and ($w|length)==length and
 (if all($w[];type=="string") then ($w|sort)==sort else all($w|keys[];. as $key|($got[$key]|fits($w[$key]))) end))
 else .==$w end;
fits($want) and (.metadata.deletionTimestamp==null)
"""
out=Path('drills')
out.mkdir(exist_ok=True)
for b in bank:
    a=b['answer'];kind=a['kind'];name=a['metadata']['name']
    if kind in ['Deployment','StatefulSet']:b['q']+=' Dùng selector và nhãn mẫu app=web, container app chạy nginx:alpine.'
    if kind in ['Job','CronJob']:b['q']+=' Container task dùng busybox:1.37, command ["echo","done"], restartPolicy Never.'
    if b['seed'] and kind=='Deployment' and 'nodeSelector' in a['spec']['template']['spec']:
        b['cli']='kubectl patch deploy web --type=json -p \'[{"op":"replace","path":"/spec/template/spec/nodeSelector","value":{"kubernetes.io/os":"linux"}}]\''
    seeds=b['seed'] or []
    if type(seeds)!=list:seeds=[seeds]
    b['fix']=any(s['kind']==kind and s['metadata']['name']==name for s in seeds)
    prep=header+("k apply -f - <<'ENDLAB'\n"+yaml.safe_dump_all(seeds,sort_keys=False)+"ENDLAB\n" if seeds else "k get pods >/dev/null\n")
    sol=yaml.safe_dump(a,sort_keys=False)
    case=check
    if kind=='Pod' and 'volumes' in a['spec']:case='(.spec.volumes |= map(select(.name=="data"))) | (.spec.containers[0].volumeMounts |= map(select(.name=="data"))) | '+case
    if kind=='NetworkPolicy':case+=' and ((.spec.ingress//[])==($want.spec.ingress//[])) and ((.spec.egress//[])==($want.spec.egress//[])) and (.spec.podSelector==$want.spec.podSelector)'
    if kind=='Role':case+=' and all(.rules[];(.resourceNames//[])==[])'
    if kind=='Service' and 'selector' in a['spec']:case+=' and .spec.selector==$want.spec.selector and .spec.type==($want.spec.type//"ClusterIP")'
    if kind=='Deployment':case+=' and (.spec.template.spec.nodeSelector//{})==($want.spec.template.spec.nodeSelector//{})'
    verify=header+'k get '+kind.lower()+'/'+name+' -o json | jq -e --argjson want '+shlex.quote(json.dumps(a,separators=(',',':')))+' '+shlex.quote(case)+' >/dev/null\necho PASS\n'
    cleanup=header+'k delete '+' '.join(dict.fromkeys(o['kind'].lower()+'/'+o['metadata']['name'] for o in [a]+seeds))+' --ignore-not-found --timeout=60s\n'
    d=out/str(b['id']).zfill(3);d.mkdir(exist_ok=True)
    for file,val in [('prepare.sh',prep),('question.md','# '+b['title']+'\n\nNamespace cka-drills\n\n'+b['q']+'\n'),('solution.yaml',('# '+b['cli']+'\n' if b['cli'] else '')+sol),('verify.sh',verify),('cleanup.sh',cleanup)]:
        (d/file).write_bytes(val.encode())
    b.update(prep=prep,verify=verify,cleanup=cleanup,solution=sol)
(out/'bank.json').write_text(json.dumps(bank,ensure_ascii=False),encoding='utf8')
print('labs',len(bank),'fix',sum(b['fix'] for b in bank))
