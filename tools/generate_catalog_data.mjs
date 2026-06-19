import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve('entry/src/main/resources/rawfile/data');

const stations = [
  ['beijing_south', '北京南站', '北京市', '北京市', 62.5, 28.4, ['jinghu_hsr', 'jingjin_intercity']],
  ['beijing_west', '北京西站', '北京市', '北京市', 61.4, 28.1, ['jingguang_hsr']],
  ['tianjin_south', '天津南站', '天津市', '天津市', 64.2, 30.8, ['jinghu_hsr', 'jingjin_intercity']],
  ['jinan_west', '济南西站', '山东省', '济南市', 65.5, 39.2, ['jinghu_hsr']],
  ['nanjing_south', '南京南站', '江苏省', '南京市', 68.2, 50.4, ['jinghu_hsr', 'huning_intercity']],
  ['shanghai_hongqiao', '上海虹桥站', '上海市', '上海市', 72.1, 54.8, ['jinghu_hsr', 'hukun_hsr', 'huning_intercity']],
  ['shanghai', '上海站', '上海市', '上海市', 72.8, 54.0, ['huning_intercity']],
  ['hangzhou_east', '杭州东站', '浙江省', '杭州市', 70.6, 57.0, ['hukun_hsr']],
  ['nanchang_west', '南昌西站', '江西省', '南昌市', 63.2, 61.0, ['hukun_hsr']],
  ['changsha_south', '长沙南站', '湖南省', '长沙市', 57.7, 64.0, ['jingguang_hsr', 'hukun_hsr']],
  ['wuhan', '武汉站', '湖北省', '武汉市', 58.5, 54.1, ['jingguang_hsr']],
  ['zhengzhou_east', '郑州东站', '河南省', '郑州市', 56.2, 43.6, ['jingguang_hsr', 'xulan_hsr']],
  ['xian_north', '西安北站', '陕西省', '西安市', 47.0, 45.9, ['xulan_hsr']],
  ['chengdu_east', '成都东站', '四川省', '成都市', 40.0, 56.0, ['chengyu_hsr']],
  ['chongqing_north', '重庆北站', '重庆市', '重庆市', 44.0, 59.0, ['chengyu_hsr']],
  ['guangzhou_south', '广州南站', '广东省', '广州市', 58.2, 77.0, ['jingguang_hsr', 'guangshengang_hsr']],
  ['shenzhen_north', '深圳北站', '广东省', '深圳市', 60.4, 80.3, ['guangshengang_hsr']],
  ['hefei_south', '合肥南站', '安徽省', '合肥市', 64.4, 51.5, ['jinghu_hsr']],
  ['shenyang_north', '沈阳北站', '辽宁省', '沈阳市', 71.5, 22.5, []],
  ['harbin_west', '哈尔滨西站', '黑龙江省', '哈尔滨市', 74.0, 13.5, []]
].map(([id, name, province, city, x, y, lines]) => ({
  id, name, province, city, x, y, lines,
  type: '铁路客运站',
  level: lines.length > 1 ? 'major' : 'normal',
  description: `${name}是${city}的重要铁路客运站，也是铁路爱好者常关注的车站之一。`
}));

const lineDefs = [
  ['jinghu_hsr', '京沪高速铁路', '高速铁路', 'beijing_south', 'shanghai_hongqiao', 350, 1318,
    ['beijing_south', 'tianjin_south', 'jinan_west', 'hefei_south', 'nanjing_south', 'shanghai_hongqiao']],
  ['jingguang_hsr', '京广高速铁路', '高速铁路', 'beijing_west', 'guangzhou_south', 350, 2298,
    ['beijing_west', 'zhengzhou_east', 'wuhan', 'changsha_south', 'guangzhou_south']],
  ['hukun_hsr', '沪昆高速铁路', '高速铁路', 'shanghai_hongqiao', 'changsha_south', 350, 2252,
    ['shanghai_hongqiao', 'hangzhou_east', 'nanchang_west', 'changsha_south']],
  ['xulan_hsr', '徐兰高速铁路', '高速铁路', 'zhengzhou_east', 'xian_north', 350, 1363,
    ['zhengzhou_east', 'xian_north']],
  ['chengyu_hsr', '成渝高速铁路', '高速铁路', 'chengdu_east', 'chongqing_north', 350, 308,
    ['chengdu_east', 'chongqing_north']],
  ['huning_intercity', '沪宁城际铁路', '城际铁路', 'nanjing_south', 'shanghai', 350, 301,
    ['nanjing_south', 'shanghai', 'shanghai_hongqiao']],
  ['jingjin_intercity', '京津城际铁路', '城际铁路', 'beijing_south', 'tianjin_south', 350, 120,
    ['beijing_south', 'tianjin_south']],
  ['guangshengang_hsr', '广深港高速铁路', '高速铁路', 'guangzhou_south', 'shenzhen_north', 350, 142,
    ['guangzhou_south', 'shenzhen_north']]
];
const stationMap = new Map(stations.map(item => [item.id, item]));
const railwayLines = lineDefs.map(([id, name, type, startStationId, endStationId, speed, length, stationIds]) => ({
  id, name, type, startStationId, endStationId, speed, length,
  provinces: [...new Set(stationIds.map(stationId => stationMap.get(stationId)?.province).filter(Boolean))],
  stationIds,
  points: stationIds.map(stationId => ({ x: stationMap.get(stationId).x, y: stationMap.get(stationId).y })),
  description: `${name}连接${stationMap.get(startStationId).name}与${stationMap.get(endStationId).name}，是中国铁路网络的重要组成部分。`
}));

const trainModels = [
  ['cr400af', 'CR400AF', '复兴号动车组', 350, '中车青岛四方'],
  ['cr400bf', 'CR400BF', '复兴号动车组', 350, '中车长春轨道客车'],
  ['crh380a', 'CRH380A', '和谐号动车组', 380, '中车青岛四方'],
  ['crh380b', 'CRH380B', '和谐号动车组', 380, '中车长春轨道客车'],
  ['crh2a', 'CRH2A', '和谐号动车组', 250, '中车青岛四方'],
  ['crh5a', 'CRH5A', '和谐号动车组', 250, '中车长春轨道客车'],
  ['crh6a', 'CRH6A', '城际动车组', 200, '中车青岛四方'],
  ['hxd1', 'HXD1', '电力机车', 120, '中车株洲电力机车'],
  ['hxd3', 'HXD3', '电力机车', 120, '中车大连机车车辆'],
  ['df11g', 'DF11G', '内燃机车', 160, '中车戚墅堰机车']
].map(([id, name, category, maxSpeed, manufacturer]) => ({
  id, name, category, maxSpeed, manufacturer,
  description: `${name}是中国铁路具有代表性的${category}型号。`,
  tags: [category, `${maxSpeed}km/h`]
}));

const terms = [
  ['emu', '动车组', '车辆', '由多节车辆固定编组、具备分布式或集中式动力的列车单元。'],
  ['catenary', '接触网', '供电', '沿电气化铁路上空架设，为电力机车和动车组提供电能的设备。'],
  ['track', '股道', '线路', '车站或区间内可供列车运行、停留和调车的铁路线路。'],
  ['platform', '站台', '车站', '供旅客上下列车及办理客运作业的设施。'],
  ['turnout', '道岔', '线路', '使车辆从一股道转入另一股道的线路连接设备。'],
  ['block', '闭塞', '信号', '保证区间内列车安全间隔运行的技术与制度。'],
  ['signal', '铁路信号', '信号', '向行车人员传达运行条件和命令的设备与显示。'],
  ['pantograph', '受电弓', '供电', '安装在电力机车或动车组顶部，从接触网获取电能的装置。'],
  ['bogie', '转向架', '车辆', '承载车体并实现走行、导向、减振和制动的车辆部件。'],
  ['coupler', '车钩', '车辆', '连接车辆并传递牵引力和冲击力的装置。'],
  ['multiple_unit', '重联', '行车', '两组或多组动车组连接后由同一司机协同控制运行。'],
  ['deadhead', '回送', '行车', '车辆不办理正常客货业务而调往另一地点的运行。'],
  ['depot', '动车所', '设施', '承担动车组停放、检查、维护和整备作业的场所。'],
  ['yard', '编组站', '车站', '以货物列车解体、编组及技术作业为主的大型车站。'],
  ['headway', '追踪间隔', '行车', '同方向相邻列车按规定保持的时间或空间间隔。'],
  ['cab_signal', '机车信号', '信号', '在司机室内连续或接近连续显示前方运行条件的设备。'],
  ['atp', '列控系统', '信号', '监督列车速度并在必要时自动实施制动的安全控制系统。'],
  ['ballast', '道砟', '线路', '铺设在轨枕下方，用于承载、排水和保持线路稳定的碎石材料。'],
  ['sleeper', '轨枕', '线路', '支承钢轨并保持轨距，将荷载传递给道床的构件。'],
  ['dynamic_train', '动集列车', '车辆', '由动力车与拖车组成、采用固定或相对固定编组的动力集中式列车。']
].map(([id, title, category, description]) => ({ id, title, category, description }));

const articles = [
  {
    id: 'train_prefixes',
    title: 'G、D、C、Z、T、K 字头列车有什么区别？',
    category: '铁路知识',
    summary: '从列车等级与运营场景认识常见车次字头。',
    content: 'G、D、C主要对应不同场景的动车组列车；Z、T、K则是常见的普速旅客列车等级。具体开行信息应以铁路官方渠道为准。'
  },
  {
    id: 'crh_and_cr',
    title: 'CRH 与 CR 有什么区别？',
    category: '车型科普',
    summary: '了解和谐号与复兴号动车组的命名体系。',
    content: 'CRH常用于和谐号动车组型号，CR系列常见于复兴号中国标准动车组。不同车型在平台、速度等级与运用场景上各有差异。'
  },
  {
    id: 'railway_photo_safety',
    title: '铁路摄影安全守则',
    category: '铁路安全',
    summary: '在合法开放区域记录铁路影像。',
    content: '请勿进入铁路封闭区域、跨越防护设施或影响行车秩序。拍摄时应服从现场管理并优先保障自身与他人安全。'
  }
];

function writeDomain(name, items) {
  const dir = path.join(root, name);
  fs.mkdirSync(dir, { recursive: true });
  const entries = items.map((item, order) => ({
    id: item.id,
    file: `${item.id}.json`,
    order,
    enabled: true
  }));
  fs.writeFileSync(path.join(dir, 'index.json'), JSON.stringify({ version: 1, entries }, null, 2) + '\n');
  for (const item of items) {
    fs.writeFileSync(path.join(dir, `${item.id}.json`), JSON.stringify(item, null, 2) + '\n');
  }
}

writeDomain('stations', stations);
writeDomain('railway_lines', railwayLines);
writeDomain('train_models', trainModels);
writeDomain('railway_terms', terms);
writeDomain('articles', articles);

console.log(`Generated ${stations.length} stations, ${railwayLines.length} lines, ${trainModels.length} train models, ${terms.length} terms and ${articles.length} articles.`);
