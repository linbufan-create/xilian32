# Hand-Solder Route First Order: Tools, Consumables and Practice Boards

**[English](#hand-solder-route-first-order-tools-consumables-and-practice-boards-english) | [中文](#手焊路线第一单-工具-耗材与练习板-中文)**

---

## Hand-Solder Route First Order: Tools, Consumables and Practice Boards (English)

Version: v0.1, 2026-12-18. Purpose: First buy general tools and practice materials. Doesn't list inventory and price, doesn't bind specific shop. Spec tiers are purchase thresholds, not already ordered or verified list.

## Conclusion First

- Can order tomorrow: Temperature-controlled iron and suitable iron tips, lead-free solder wire, no-clean flux, desoldering braid, tweezers, magnifier, ESD wrist strap and mat, digital multimeter, adjustable current-limited power supply, smoke extraction and cleaning supplies, two practice boards.
- Must wait for model determined then buy: FPGA/processor chip, its decoupling capacitors and power devices, oscillator, config memory, downloader/JTAG probe, SDRAM chips and matching adapter board. These can't be ordered based on today's info.
- Don't buy first round: Ball grid array (BGA) and kits expecting hot air gun direct-solder BGA, QFN practice kit, non-temperature-controlled iron, unknown-source power supply and hot air station, plumbing acid flux. This route only practices exposed-pin packages: QFP/LQFP with four-side exposed pins, TSOP and normal small-outline chips with two-side exposed pins.
- Safety default: Home首选 lead-free solder; flux smoke must be exhausted nearby and ventilation strengthened; before power-on use current-limited supply for first power-up, don't directly connect high-current adapter.

## Budget Tiers

Three tiers are cumulative, only indicate relative cost. A can start work, B recommended for people preparing to do boards long-term, C is comfortable or high-frequency rework config. Doesn't list specific price, doesn't infer inventory.

| Item | Tier A: Entry sufficient | Tier B: Solid recommended | Tier C: Ample config | When to buy |
|---|---|---|---|---|
| Soldering iron | Regular brand, grounded and ESD-safe, temperature adjustable with temperature display; ~60W class; at least one 1.0-2.0mm马蹄/knife tip suitable for drag soldering, one pointed or small knife tip | More stable brand solder station, fast heat-up, have original or reliable replacement tips; spare one马蹄 tip and small knife tip | High-end brand solder station or professional rework station, tips complete | Now |
| Hot air gun | Optional, first use iron to practice exposed pins; can start without buying | Have digital temp control and airflow independent hot air rework station, with small-diameter nozzle, ESD-safe | Brand rework station, iron and hot air can coordinate, accessories complete | A can delay; B/C now |
| Solder wire | 0.6mm or 0.8mm lead-free grade like SAC305, core no-clean, small roll; 0.5mm fine wire as needed | Same left, choose brand with checkable datasheet and batch, spare one fine one coarse | Same left, can also spare ultra-fine solder paste or wire for rework | Now |
| Flux | No-clean flux gel or pen, package has ingredients and usage; don't buy acid plumbing flux | Same left, spare one gel and one pen | Same left, can spare rework flux paste | Now |
| Desoldering braid, cleaning | ~1.5mm and 2.5mm flux-containing desoldering braid; brass wire cleaning ball; 99% isopropyl or dedicated cleaner, dust-free swabs/small brush | Spare desoldering braid and replacement tips; lidded solvent bottle | Same left, spare different-width braid and rework consumables | Now |
| Tweezers, cutters and辅料 | ESD-safe fine-tip tweezers one, heat-resistant silicone mat or high-temp mat, few high-temp tapes | Also spare bent tweezers, diagonal cutters, spare iron tips | Same left, add vacuum nozzle pickup pen, tweezers complete | Now |
| Inspection magnification | Lamp magnifier or head-mounted magnifier, ~10x, combined with phone macro photography | Better binocular stereo microscope, see clearly 0.5mm pin bridges and cold joints | Professional stereo microscope and good lighting | A now; upgrade later |
| Digital multimeter | Regular brand, DC voltage, resistance, continuity beep, diode range; probes intact | Same left, higher digits and faster continuity response, finer probes | Brand true RMS meter, spare fine-pin probes | Now |
| Programmable or adjustable current-limited supply | Single-channel adjustable CV/CC or current-limited supply, have short-circuit protection, output can be disabled; sufficient for 5V practice board and low-power verification | Dual-channel independent adjustable current-limited supply, each channel can independently set current limit, voltage current display clear | Three-channel or dual-channel higher-spec linear supply, better precision | Now; if only buy single-channel, later verify core board multi-rail power needs另配 |
| Smoke ventilation | Work by window or ventilated place, use exhaust fan to抽 smoke away from face and out, near solder joint; don't directly blow smoke at face | Desktop smoke absorber with activated carbon, suction port near workpiece, combined with ventilation | Better extraction arm or external-exhaust smoke extraction, activated carbon filter replaceable | Now |
| ESD protection | ESD wrist strap, connect reliable ground terminal; ESD table mat尽量配齐 | Wrist strap plus table mat plus ground wire, regular check | Complete ESD workstation | Now |
| Basic practice board | Set low-voltage DC input, include 0805 or similar SMD and SOIC small chips, LED visible, with test points or header soldering kit | Same left, add purchase one spare set | Same left, buy one or two extra sets for failure re-practice | Now |
| 0.5mm QFP practice board | Set four-side exposed pins, 0.5mm pitch QFP/LQFP kit, with schematic, test points, LED or measurable signal; common LQFP48 or so | Same left, two sets plus spare practice chips | Same left, multiple sets or higher-difficulty 0.5mm multi-pin board | Now |
| Soldering辅助 | None | Good wire cutters, desoldering helper optional, small tool tray | Rework nozzles, preheater station etc. add as needed | Later |

## How to Distinguish When Ordering

1. Iron: Ask clearly whether 220V local plug, have ground pin, have temp control and replaceable heating element. Only indicator light no temp control普通 iron don't buy. Drag-soldering four-side pins mainly rely on马蹄 or knife tip, don't only buy needle-pointed tip. Brand only as search direction, e.g. Hakko, Weller, Quick, JBC etc. all have different tiers, don't lock model, per authenticity, local voltage, after-sales and replacement tip supply.
2. Solder: Prefer lead-free. SAC305 melting point ~217°C, slightly harder to wet than traditional leaded eutectic ~183°C, but home doesn't introduce lead contamination. Don't suggest beginner secretly use leaded solder for easier soldering; if明确坚持 leaded, must have separate set of iron tips and mat, wear gloves, no eating/drinking, wash hands, waste collected separately, keep children/pets away. Ventilation necessary for both types, because harmful is flux smoke and particles, not only determined by lead.
3. Flux: Rosin and no-clean gel also need smoke extraction, repeated heating produces irritating substances. Ventilation and nearby suction more important than whether smells fragrant. Don't use hydrochloric acid, zinc chloride, plumbing acid wash paste.
4. Hot air: For普通 QFP/TSOP, after proficiency iron plus flux and desoldering braid can drag-solder and rework; hot air convenient for removing old parts and fixing bridges, but not first-day necessary. If buy, choose model with digital temp control, adjustable airflow, have suitable small nozzle; when hot air blowing board fix board well, avoid blowing away small capacitors, don't blow at people and face, turn off after use and wait nozzle cool.
5. Adjustable current-limited supply: First distinguish CV and CC. Before first power-up set correct voltage no-load, set very small current limit, connect wires then turn on output, observe whether hits current limit. Fixed adapter without CC or current limit knob can't replace. Single-channel first for practice board can; later core board has multiple voltage rails, multi-channel independent current limit safer.
6. Multimeter: Buy one with reliable continuity beep, before power-up measure power-to-ground resistance, after soldering check adjacent pin continuity, after power-up measure each rail voltage. Don't use its current range to measure voltage.
7. Practice board: Prefer DC low-voltage powered, have silkscreen and schematic, have LED or header test points, can first check bridges without power then power to see effect. 4-side QFP practice must mark 0.5mm pitch and chip pins exposed, not QFN bottom pads, not BGA. If can only find 0.8mm LQFP, first use it to enter, then补一套 0.5mm; don't directly use final FPGA chip as first practice board.
8. ESD: Wrist strap must connect reliable ground terminal via ground wire, not wearing on hand makes it useful. Before taking FPGA and memory first touch grounded table mat, chips stay in ESD packaging until use; don't wear sweater on synthetic carpet rubbing then take chips.

## Must Buy After Chip and Memory Selection

| Postponed item | Why wait | What threshold to buy by then |
|---|---|---|
| FPGA/processor chip | Currently not yet synthesized, whether resources sufficient, package stable on sale all undetermined; can't first buy expensive then solder坏 | First get target vendor synthesis report, then check on-sale package, materials and supply |
| Core power chips and inductors/capacitors | Voltage, current and power-on sequence determined by final FPGA | Per final device datasheet recommended circuit and power estimate |
| Active crystal oscillator or crystal | Frequency, output level and load capacitance determined by final clock scheme | First confirm board需求, don't guess |
| SPI config Flash | Supported capacity, command set, package and vendor tool绑定 | Use final FPGA vendor compatibility list wide-body SOIC etc. easy-solder packages |
| USB-to-JTAG downloader | Two FPGA vendors' download protocol, voltage and software support differ | First decide ECP5 or Gowin or other, then buy corresponding download cable; external USB-to-serial 3.3V module more universal, can also wait for interface determined |
| SDRAM storage chips | Capacity, width, package and lifecycle待最后核验; don't suggest stockpile first | Prefer 3.3V exposed-pin SDR SDRAM TSOP, first look at official datasheet and on-sale status |
| TSOP adapter/practice board and test clip | Depends on final storage package and pin pitch | Wait storage model determined then buy matching test socket or adapter board |
| Oscilloscope or high-speed probe | Not practice board necessary; wait确定要调 SDRAM timing then select | At least can see clearly target clock rise edge and setup/hold margin; bandwidth and probe load must match, entry can first borrow or use later |
| Prototype PCB and stencil | Can't use practice board replace formal core board, but formal board must wait schematic, package and checklist finalized | First draw and have someone review, then order; don't blind-buy off-the-shelf PCIe BGA core board |

## Safe Usage of First Practice Board

- Before soldering: Ventilation, clear desk, wrist strap grounded, only keep needed parts. After eating full and drinking water leave work area before eating again.
- During soldering: Iron back to metal stand, don't rest hot tip on wire; flux smoke exhausted upward. Rework failure suck solder clean and redo, don't rely on猛压猛烫; multiple heating hurts pads.
- After soldering: First power off cool, visual inspection and magnifier check bridges, multimeter check power and ground, then check adjacent pins. First power-up use current-limited supply, start from low-voltage correct value and conservative current limit; if焦味, smoke, current hits limit immediately shut off and disconnect load check, don't repeatedly power on碰运气.
- After use: Iron tip tin for protection, turn off hot air and cool, clean, wash hands. Leaded and lead-free materials never mix tools and mats.

## Sources and Boundaries

- Tools and tiers are general electronic assembly engineering suggestions, not purchased, not measured, don't claim any brand or shop definitely has stock.
- Candidate packages and chip resources see main plan hand_solder_board_plan.md; this list only solves first practice and first配齐 safe workstation. Formal core board BOM not in this list.

---

## 手焊路线第一单: 工具, 耗材与练习板 (中文)

版本: v0.1, 2026-12-18. 用途: 先买通用工具和练手材料. 不列库存与价格, 不绑定具体店铺. 规格档位是选购门槛, 不是已经下单或验证过的清单.

## 先给结论

- 明天可以下单: 温控烙铁及合适烙铁头, 无铅焊锡丝, 免清洗助焊剂, 吸锡带, 镊子, 放大镜, 防静电手环和垫, 数字万用表, 可调限流电源, 排烟和清洁用品, 两块练习板.
- 必须等型号确定再买: FPGA/处理器芯片, 它的去耦电容和电源器件, 振荡器, 配置存储器, 下载器/JTAG 探头, SDRAM 颗粒及配套转接板. 这些不能凭今天的信息下单.
- 首轮不要买: 球脚封装(BGA)及指望热风枪直焊 BGA 的套件, QFN 练习套件, 无温控烙铁, 来路不明的电源和热风台, 管道用酸性助焊剂. 本路线只练外露引脚封装: 四边外露引脚的 QFP/LQFP, 两边外露引脚的 TSOP 和普通小外形芯片.
- 安全默认: 家用首选无铅焊锡; 助焊剂烟必须就近排走并加强通风; 上电前先用限流电源做第一次通电, 不直接接大电流适配器.

## 预算档位

三档是累加关系, 只表示相对花费. A 能开工, B 推荐给准备长期做板的人, C 是舒适或高频返修配置. 不列具体价格, 不推断库存.

| 项目 | A 档: 入门够用 | B 档: 稳妥推荐 | C 档: 充裕配置 | 什么时候买 |
|---|---|---|---|---|
| 电烙铁 | 正规品牌, 接地且防静电, 温度可调并有温度显示; 60W 级左右; 至少一只适合拖焊的 1.0-2.0mm 马蹄/刀形头, 一只尖头或小刀头 | 更稳定的品牌焊台, 升温快, 有原厂或可靠替换头; 多备一只马蹄头和小刀头 | 高端品牌焊台或专业返修焊台, 头子齐全 | 现在 |
| 热风枪 | 可选, 先用烙铁练外露引脚; 不买也能开始 | 有数显温控和气流的独立热风返修台, 配小口径喷嘴, 防静电 | 品牌返修台, 烙铁和热风可协同, 配件齐全 | A 可缓; B/C 现在 |
| 焊锡丝 | 0.6mm 或 0.8mm 无铅牌号如 SAC305, 药芯免清洗, 小卷; 0.5mm 细丝按需 | 同左, 选可查规格书和批次的品牌, 备一细一粗 | 同左, 可再备超细锡膏或锡线用于返修 | 现在 |
| 助焊剂 | 免清洗助焊剂凝胶或笔, 包装有成分和用法; 不要买酸性水暖助焊剂 | 同左, 备一支凝胶和一支笔 | 同左, 可备返修用助焊膏 | 现在 |
| 吸锡带, 清洁 | 1.5mm 和 2.5mm 左右带助焊剂吸锡带; 黄铜丝清洁球; 99% 异丙醇或专用清洗剂, 无尘棉签/小刷 | 多备吸锡带和替换头; 有盖溶剂瓶 | 同左, 备不同宽度吸锡带和返修耗材 | 现在 |
| 镊子, 剪钳及辅料 | 防静电细尖镊子一只, 耐热硅胶垫或耐高温垫, 少量高温胶带 | 再备弯头镊子, 斜口钳, 备用烙铁头 | 同左, 加真空吸嘴吸笔, 镊子齐全 | 现在 |
| 检查放大 | 有灯放大镜或头戴放大镜, 约 10 倍, 配合手机微距拍照 | 较好的双目体视显微镜, 看清 0.5mm 引脚桥连和虚焊 | 专业体视显微镜和良好照明 | A 现在; 升级后置 |
| 数字万用表 | 正规品牌, 直流电压, 电阻, 通断蜂鸣, 二极管档; 表笔完好 | 同左, 较高位数和更快通断响应, 表笔更细 | 品牌真有效值表, 备细针表笔 | 现在 |
| 程控或可调限流电源 | 单路可调恒压恒流或限流电源, 有短路保护, 输出可关闭; 足以做 5V 练习板和低功耗验证 | 双路独立可调限流电源, 每路能独立设电流上限, 电压电流显示清楚 | 三路或双路更高规格线性电源, 精度更好 | 现在; 如只买单路, 以后核验核心板多路供电需另配 |
| 排烟通风 | 窗边或通风处工作, 用排风机把烟抽离脸部并排出, 靠近焊点; 不直接对着脸吹散烟 | 带活性炭的台式吸烟仪, 抽烟口靠近工件, 配合通风 | 更好抽风臂或外排式排烟, 活性炭滤芯可更换 | 现在 |
| 静电防护 | 防静电手环, 连接可靠接地端; 防静电台垫尽量配齐 | 手环加台垫加接地线, 定期检查 | 完整 ESD 工位 | 现在 |
| 基础练习板 | 一套低压直流输入, 含 0805 或类似贴片和 SOIC 小芯片, LED 可见, 带测试点或排针的焊接套件 | 同左, 加购一套备用 | 同左, 多买一两套给失败重练 | 现在 |
| 0.5mm QFP 练习板 | 一套四边外露引脚, 0.5mm 间距的 QFP/LQFP 套件, 带原理图, 测试点, LED 或可测信号; 常见 LQFP48 左右 | 同左, 两套加备用练习芯片 | 同左, 多套或更高难度的 0.5mm 多引脚板 | 现在 |
| 焊接辅助 | 无 | 好用的剪线钳, 吸锡帮手可选, 小工具盘 | 返修风嘴, 预热台等按需要再加 | 后置 |

## 下单时怎么辨别

1. 烙铁: 问清楚是否 220V 本地插头, 有接地脚, 有温控和发热芯可更换. 只有指示灯不调温的普通烙铁不买. 拖焊四边引脚主要靠马蹄或刀头, 不要只买尖如针的头. 品牌只作为检索方向, 如 Hakko, Weller, Quick, JBC 等均有不同档次, 不锁定型号, 以真伪, 本地电压, 售后和替换头供应为准.
2. 焊锡: 首选无铅. SAC305 熔点约 217 摄氏度, 比传统含铅共晶锡约 183 摄氏度更难润湿一点, 但家用不引入铅污染. 不建议新手为求好焊偷偷用含铅锡; 若明确坚持含铅, 必须单独一套烙铁头和垫子, 戴手套, 不饮食, 洗手, 废料单独收集, 不让儿童宠物接触. 通风对两种锡都必需, 因为有害的是助焊剂烟和颗粒, 不是只由铅决定.
3. 助焊剂: 松香和免清洗凝胶也要排烟, 反复加热产生刺激性物质. 通风和就近吸烟比闻起来香不香重要. 不要用盐酸, 氯化锌, 水暖酸洗膏.
4. 热风: 对普通 QFP/TSOP, 熟练后烙铁加助焊剂和吸锡带就能拖焊和返修; 热风方便拆旧件和修桥连, 但不是首日必需. 若买, 选带数显温控, 气流可调, 有合适小喷嘴的型号; 热风吹板时固定好板子, 避免吹飞小电容, 别朝人和脸吹, 用后关闭并等喷嘴冷却.
5. 可调限流电源: 先分清恒压和恒流. 第一次上电前空载设定正确电压, 设一个很小的电流上限, 接好线再开输出, 观察是否触限流. 没有恒流或限流旋钮的固定适配器不能替代. 单路先用于练习板可以; 以后核心板有多条电压轨, 多路独立限流更安全.
6. 万用表: 买能可靠通断蜂鸣的, 上电前量电源对地电阻, 焊后查相邻引脚通断, 上电后测各轨电压. 不用它的电流档去量电压.
7. 练习板: 优先选直流低压供电, 有丝印和原理图, 有 LED 或排针测试点, 可以先不通电查桥连再通电看效果. 4 边 QFP 练习一定要标明 0.5mm 间距且芯片引脚外露, 不是 QFN 底部焊盘, 不是 BGA. 若只能找到 0.8mm LQFP, 先用它入门, 再补一套 0.5mm; 不要直接拿最终 FPGA 芯片当第一块练习板.
8. 防静电: 手环必须通过接地线接可靠接地端, 不是戴在手上就有用. 拿 FPGA 和内存前先摸接地台垫, 芯片留在防静电包装里直到使用; 不要穿毛衣在化纤地毯上揉搓再拿芯片.

## 必须在芯片和内存选型之后再买

| 后置项目 | 为什么等 | 到时按什么门槛买 |
|---|---|---|
| FPGA/处理器芯片 | 目前尚未综合, 资源是否足够, 封装是否稳定在售都没定; 不能先买贵的焊坏 | 先得到目标厂商综合报告, 再核对在售封装, 资料和供货 |
| 核心电源芯片和电感电容 | 调压值, 电流和上电时序由最终 FPGA 决定 | 按最终器件数据手册推荐电路和功耗估算 |
| 有源晶振或晶体 | 频率, 输出电平和负载电容由最终时钟方案决定 | 先确认板子需求, 不凭猜测定 |
| SPI 配置 Flash | 支持的容量, 命令集, 封装和厂商工具绑定 | 用最终 FPGA 厂商兼容列表里的宽体 SOIC 等易焊封装 |
| USB 转 JTAG 下载器 | 两家 FPGA 的下载协议, 电压和软件支持不同 | 先定 ECP5 还是高云或其他, 再买对应的下载线; 外部 USB 转串口 3.3V 模块通用性稍强, 也可等接口确定 |
| SDRAM 存储颗粒 | 容量, 位宽, 封装和生命周期待最后核验; 不建议先囤 | 优先 3.3V 带外露引脚的 SDR SDRAM TSOP, 先看官方数据手册和在售状态 |
| TSOP 转接/练习板和测试夹 | 取决于最终存储封装和引脚间距 | 等存储型号确定后买匹配的测试座或转接板 |
| 示波器或高速探头 | 不是练习板必需; 等确定要调 SDRAM 时序再选 | 至少能看清目标时钟的上升沿和建立保持余量; 带宽和探头负载要匹配, 入门可先借用或后用 |
| 打样电路板和钢网 | 不能用练习板代替正式核心板, 但正式板必须等原理图, 封装和检查清单定稿 | 先画完并有人复核, 再下单; 不用盲买现成 PCIe 球脚核心板 |

## 第一块练习板的安全用法

- 焊前: 通风, 清桌面, 手环接地, 只留需要的零件. 吃饱和喝水后离开工作区再进食.
- 焊中: 烙铁放回金属支架, 不把热头搭在电线上; 助焊剂烟向上排走. 返修失败就把锡吸净重来, 不靠猛压猛烫; 多次加热会伤焊盘.
- 焊后: 先断电冷却, 目检和放大镜查桥连, 万用表查电源与地, 再查相邻引脚. 第一次加电使用限流电源, 从低压正确值和保守限流开始; 有焦味, 冒烟, 电流触限立即关断并断开负载检查, 不反复上电碰运气.
- 用后: 烙铁头上锡保护, 关热风并冷却, 清洁, 洗手. 含铅和不含铅材料绝不混用工具和垫子.

## 来源和边界

- 工具和档位是通用电子装配工程建议, 未采购, 未实测, 不声称任何品牌或店铺一定有货.
- 候选封装和芯片资源见主计划 hand_solder_board_plan.md; 本清单只解决先练手和先配齐安全工位. 正式核心板 BOM 不在本清单中.
