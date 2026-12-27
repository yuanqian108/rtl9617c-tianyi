'use strict';
'require view';
'require fs';
'require ui';

return view.extend({
	load: function() {
		return fs.exec('/usr/sbin/rtl9617c-dpi-mode', ['status']).then(function(res) {
			return (res.stdout || '').trim();
		}).catch(function() { return 'unknown'; });
	},

	render: function(status) {
		var cur = (status === 'oaf') ? 'oaf' : 'qos';
		var sel = E('select', { 'class': 'cbi-input-select' }, [
			E('option', { value: 'qos' }, 'qos - 智能硬件流控 v2（rtl9617c DPI + L3FE 硬件分载）'),
			E('option', { value: 'oaf' }, 'oaf - OpenAppFilter 家长控制（停用 qos-v2 并关硬件分载）')
		]);
		sel.value = cur;

		var curText = E('p', {}, '当前模式：' + (cur === 'qos' ? 'qos（智能硬件流控 v2）' : 'oaf（OpenAppFilter）'));
		var out = E('pre', { 'style': 'white-space: pre-wrap' }, '');
		var btn = E('button', { 'class': 'btn cbi-button cbi-button-apply' }, '应用切换');
		btn.addEventListener('click', function(ev) {
			ev.preventDefault();
			btn.disabled = true;
			var mode = sel.value;
			fs.exec('/usr/sbin/rtl9617c-dpi-mode', ['set', mode]).then(function(res) {
				out.textContent = (res.stdout || '') + (res.stderr || '');
				ui.addNotification(null, E('p', '已切换到 ' + mode + ' 模式，正在刷新页面…'), 'info');
				window.setTimeout(function() { window.location.reload(); }, 1500);
			}).catch(function(err) {
				out.textContent = '切换失败: ' + (err && err.message ? err.message : err);
				btn.disabled = false;
			});
		});

		return E('div', { 'class': 'cbi-map' }, [
			E('h2', {}, 'DPI 模式切换'),
			E('div', { 'class': 'cbi-map-descr' },
				'两套 DPI 引擎（rtl9617c QoS v2 与 OpenAppFilter）不能同时开启：切到 oaf 会停用并禁用 QoS v2、关闭硬件流分载（否则已分载的流绕过 OAF）；切回 qos 会恢复原来的分载设置并重启 QoS v2。'),
			E('div', { 'class': 'cbi-section' }, [
				curText,
				E('div', { 'class': 'cbi-value' }, [
					E('label', { 'class': 'cbi-value-title' }, '选择模式'),
					sel
				]),
				E('div', {}, [ btn ]),
				out
			]),
			E('p', { 'class': 'cbi-map-descr' }, 'OAF 的设置页在 服务 → 应用过滤。切换后建议重启一次路由器，确保内核模块/规则干净。')
		]);
	}
});
